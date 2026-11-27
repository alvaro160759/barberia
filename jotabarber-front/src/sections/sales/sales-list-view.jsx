import { useState, useEffect } from 'react';

import Button from '@mui/material/Button';

import { paths } from 'src/routes/paths';
import { useRouter } from 'src/routes/hooks';

import { useSales } from 'src/hooks/use-sales';
import { useBoolean } from 'src/hooks/use-boolean';
import { useBranches } from 'src/hooks/use-branches';
import { useConfirmedAppointments } from 'src/hooks/use-confirmed-appointments';

import { hasPermission } from 'src/utils/permissions';

import { DashboardContent } from 'src/layouts/dashboard';

import { useTable } from 'src/components/table';
import { Iconify } from 'src/components/iconify';
import { SplashScreen } from 'src/components/loading-screen';
import { CustomBreadcrumbs } from 'src/components/custom-breadcrumbs';

import { SaleEditDialog } from './sale-edit-dialog';
import { SalesTable } from './components/sales-table';
import { SalesFilters } from './components/sales-filters';
import { SalesKpiCards } from './components/sales-kpi-cards';
import { SaleDetailDialog } from './components/sale-detail-dialog';
import { CancelSaleDialog } from './components/cancel-sale-dialog';
import { ConfirmedAppointmentsCard } from './components/confirmed-appointments-card';

export function SalesListView() {
  const router = useRouter();
  const { branches, fetchBranches } = useBranches();
  const table = useTable();
  const detailDialog = useBoolean();

  const {
    sales,
    loading,
    totalSales,
    todaySales,
    methodTotals,
    fetchSales,
    fetchSaleDetail,
    cancelSale,
  } = useSales();

  const {
    appointments: confirmedAppointments,
    loading: appointmentsLoading,
    fetchConfirmedAppointments,
  } = useConfirmedAppointments();

  const [selectedSale, setSelectedSale] = useState(null);
  const [saleDetail, setSaleDetail] = useState(null);
  const [detailLoading, setDetailLoading] = useState(false);
  const [cancelTarget, setCancelTarget] = useState(null);
  const [cancelReason, setCancelReason] = useState('');
  const [cancelling, setCancelling] = useState(false);
  const [editTarget, setEditTarget] = useState(null);
  const canCancel = hasPermission('sales.cancel');
  const canEdit = hasPermission('sales.edit');

  // Filtros
  const today = new Date().toISOString().split('T')[0];
  const [filterFromDate, setFilterFromDate] = useState(today);
  const [filterToDate, setFilterToDate] = useState(today);
  const [filterBranch, setFilterBranch] = useState(null);
  const [search, setSearch] = useState('');

  // Cargar sedes al montar
  useEffect(() => {
    fetchBranches();
  }, [fetchBranches]);

  useEffect(() => {
    fetchSales({ from: filterFromDate, to: filterToDate, branchId: filterBranch?.id });
  }, [fetchSales, filterFromDate, filterToDate, filterBranch]);

  useEffect(() => {
    fetchConfirmedAppointments();
  }, [fetchConfirmedAppointments]);

  const handleViewDetail = async (row) => {
    setSelectedSale(row);
    setSaleDetail(null);
    detailDialog.onTrue();
    setDetailLoading(true);
    try {
      setSaleDetail(await fetchSaleDetail(row.id));
    } catch (err) {
      console.error('Error loading sale detail:', err);
    } finally {
      setDetailLoading(false);
    }
  };

  const handleCancelSale = async () => {
    if (!cancelTarget || !cancelReason.trim()) return;
    setCancelling(true);
    try {
      await cancelSale(cancelTarget.id, cancelReason.trim());
      setCancelTarget(null);
      setCancelReason('');
      fetchSales({ from: filterFromDate, to: filterToDate, branchId: filterBranch?.id });
      fetchConfirmedAppointments();
    } catch (err) {
      console.error('Error cancelling sale:', err);
      alert(err?.response?.data?.message || 'No se pudo anular la venta.');
    } finally {
      setCancelling(false);
    }
  };

  const handleClearFilters = () => {
    setFilterFromDate(today);
    setFilterToDate(today);
    setFilterBranch(null);
    setSearch('');
  };

  const handleSaved = () => {
    fetchSales({ from: filterFromDate, to: filterToDate, branchId: filterBranch?.id });
    fetchConfirmedAppointments();
  };

  const dataFiltered = sales.filter((s) => {
    const q = search.trim().toLowerCase();
    if (!q) return true;
    const haystack = [
      s.number,
      s.customer_first_name,
      s.customer_last_name,
      s.customer_document,
      s.barber_first_name,
      s.barber_last_name,
    ]
      .filter(Boolean)
      .join(' ')
      .toLowerCase();
    return haystack.includes(q);
  });

  return (
    <DashboardContent>
      <CustomBreadcrumbs
        heading="Ventas"
        links={[
          { name: 'Dashboard', href: paths.dashboard.root },
          { name: 'Gestión', href: '#' },
          { name: 'Ventas' },
        ]}
        action={
          <Button
            variant="contained"
            startIcon={<Iconify icon="mingcute:add-line" />}
            onClick={() => router.push(paths.dashboard.sales.serviceRegistration)}
          >
            Nueva venta
          </Button>
        }
        sx={{ mb: { xs: 3, md: 5 } }}
      />

      <SalesKpiCards
        totalSales={totalSales}
        todaySales={todaySales}
        methodTotals={methodTotals}
        sales={sales}
      />

      <ConfirmedAppointmentsCard
        appointments={confirmedAppointments}
        loading={appointmentsLoading}
      />

      <SalesFilters
        fromDate={filterFromDate}
        toDate={filterToDate}
        branch={filterBranch}
        search={search}
        branches={branches}
        onFromDate={setFilterFromDate}
        onToDate={setFilterToDate}
        onBranch={setFilterBranch}
        onSearch={setSearch}
        onClear={handleClearFilters}
      />

      {loading ? (
        <SplashScreen />
      ) : (
        <SalesTable
          table={table}
          rows={dataFiltered}
          onView={handleViewDetail}
          onEdit={setEditTarget}
          onCancel={(row) => { setCancelReason(''); setCancelTarget(row); }}
          canEdit={canEdit}
          canCancel={canCancel}
        />
      )}

      <SaleDetailDialog
        open={detailDialog.value}
        sale={selectedSale}
        detail={saleDetail}
        loading={detailLoading}
        onClose={detailDialog.onFalse}
      />

      <CancelSaleDialog
        sale={cancelTarget}
        reason={cancelReason}
        onReasonChange={setCancelReason}
        onConfirm={handleCancelSale}
        onClose={() => setCancelTarget(null)}
        cancelling={cancelling}
      />

      <SaleEditDialog
        open={!!editTarget}
        sale={editTarget}
        onClose={() => setEditTarget(null)}
        onSaved={handleSaved}
      />
    </DashboardContent>
  );
}
