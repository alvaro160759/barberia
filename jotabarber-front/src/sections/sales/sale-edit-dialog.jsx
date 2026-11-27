import { useMemo, useState, useEffect } from 'react';

import Chip from '@mui/material/Chip';
import Stack from '@mui/material/Stack';
import Button from '@mui/material/Button';
import Dialog from '@mui/material/Dialog';
import Skeleton from '@mui/material/Skeleton';
import TextField from '@mui/material/TextField';
import Typography from '@mui/material/Typography';
import DialogTitle from '@mui/material/DialogTitle';
import DialogActions from '@mui/material/DialogActions';
import DialogContent from '@mui/material/DialogContent';

import { useSales } from 'src/hooks/use-sales';
import { usePosBootstrap } from 'src/hooks/use-pos-bootstrap';

import { salesApi } from 'src/actions/sales';

import { PaymentSplit } from './components/payment-split';
import { SaleItemsEditor } from './components/sale-items-editor';
import { money, filterPosPaymentMethods } from './utils/sale-utils';
import { SaleTotalsSummary } from './components/sale-totals-summary';

export function SaleEditDialog({ open, sale, onClose, onSaved }) {
  const { fetchSaleDetail } = useSales();
  const { loadBootstrap } = usePosBootstrap();

  const [detail, setDetail] = useState(null);
  const [catalog, setCatalog] = useState(null);
  const [loading, setLoading] = useState(false);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  const [serviceRows, setServiceRows] = useState([]);
  const [productRows, setProductRows] = useState([]);
  const [notes, setNotes] = useState('');
  const [paymentRows, setPaymentRows] = useState([{ methodId: null, amount: '' }]);
  const [paymentMethods, setPaymentMethods] = useState([]);

  const services = useMemo(() => catalog?.services || [], [catalog]);
  const products = useMemo(() => catalog?.products || [], [catalog]);
  const employees = useMemo(() => (catalog?.employees || []).filter((e) => e.active !== false), [catalog]);

  useEffect(() => {
    if (!open || !sale) return undefined;
    setLoading(true);
    setError('');
    setDetail(null);
    setCatalog(null);
    Promise.all([
      fetchSaleDetail(sale.id),
      loadBootstrap(),
    ])
      .then(([d, b]) => {
        const bootData = b || {};
        setDetail(d);
        setCatalog({ services: bootData.services || [], products: bootData.products || [], employees: bootData.employees || [] });
        setPaymentMethods(bootData.payment_methods || []);
        const pays = d?.payments || [];
        setPaymentRows(
          pays.length > 0
            ? pays.map((p) => ({ methodId: p.payment_method_id ?? null, amount: Number(p.amount) || '' }))
            : [{ methodId: null, amount: '' }]
        );
        setServiceRows((d?.services || []).map((s) => ({
          service_id: s.service_id,
          barber_id: s.barber_id,
          quantity: Number(s.quantity) || 1,
          discount_amount: Number(s.discount_amount) || 0,
        })));
        setProductRows((d?.products || []).map((p) => ({
          product_id: p.product_id,
          quantity: Number(p.quantity) || 1,
          discount_amount: Number(p.discount_amount) || 0,
        })));
        setNotes(d?.notes || '');
      })
      .catch((err) => setError(err?.message || 'No se pudo cargar la venta.'))
      .finally(() => setLoading(false));
    return undefined;
  }, [open, sale, fetchSaleDetail, loadBootstrap]);

  const totals = useMemo(() => {
    let subtotal = 0;
    let discounts = 0;
    serviceRows.forEach((r) => {
      const svc = services.find((s) => s.id === r.service_id);
      subtotal += Number(r.quantity || 0) * Number(svc?.price || 0);
      discounts += Number(r.discount_amount || 0);
    });
    productRows.forEach((r) => {
      const prod = products.find((p) => p.id === r.product_id);
      subtotal += Number(r.quantity || 0) * Number(prod?.price || 0);
      discounts += Number(r.discount_amount || 0);
    });
    return { subtotal, discounts, total: subtotal - discounts };
  }, [serviceRows, productRows, services, products]);

  const posPaymentMethods = useMemo(() => filterPosPaymentMethods(paymentMethods), [paymentMethods]);

  const validPayments = paymentRows.filter((p) => p.methodId && Number(p.amount) > 0);
  const paymentsSum = validPayments.reduce((sum, p) => sum + Number(p.amount), 0);
  const paymentsPending = Math.max(totals.total - paymentsSum, 0);
  const paymentsValid = validPayments.length > 0 && paymentsSum <= totals.total + 0.005;
  const canSave = !loading && !saving && serviceRows.length + productRows.length > 0 && paymentsValid;

  const handleSave = async () => {
    setSaving(true);
    setError('');
    try {
      await salesApi.update(sale.id, {
        notes: notes || null,
        payments: validPayments.map((p) => ({
          payment_method_id: p.methodId,
          amount: Number(p.amount).toFixed(2),
        })),
        services: serviceRows
          .filter((r) => r.service_id && r.barber_id)
          .map((r) => ({
            service_id: r.service_id,
            barber_id: r.barber_id,
            quantity: Number(r.quantity) || 1,
            discount_amount: Number(r.discount_amount) || 0,
          })),
        products: productRows
          .filter((r) => r.product_id)
          .map((r) => ({
            product_id: r.product_id,
            quantity: Number(r.quantity) || 1,
            discount_amount: Number(r.discount_amount) || 0,
          })),
      });
      onSaved?.();
      onClose?.();
    } catch (err) {
      setError(err?.message || 'No se pudo actualizar la venta.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <Dialog open={open} onClose={() => !saving && onClose?.()} maxWidth="md" fullWidth>
      <DialogTitle>Editar venta {sale?.id ? `- N° ${sale.id}` : ''}</DialogTitle>
      <DialogContent dividers>
        {loading ? (
          <Stack spacing={1}>
            {[...Array(4)].map((_, i) => <Skeleton key={i} variant="rounded" height={48} />)}
          </Stack>
        ) : (
          <Stack spacing={2.5}>
            {paymentsPending > 0.005 && (
              <Chip
                size="small"
                color="info"
                variant="outlined"
                label={`Quedará pendiente: ${money(paymentsPending)}`}
              />
            )}

            <SaleItemsEditor
              services={services}
              products={products}
              employees={employees}
              serviceRows={serviceRows}
              productRows={productRows}
              onServiceRowsChange={setServiceRows}
              onProductRowsChange={setProductRows}
            />

            {posPaymentMethods.length > 0 && (
              <PaymentSplit
                paymentMethods={posPaymentMethods}
                rows={paymentRows}
                total={totals.total}
                onChange={setPaymentRows}
                onAdd={() => setPaymentRows([...paymentRows, { methodId: null, amount: '' }])}
                onRemove={(i) => setPaymentRows(paymentRows.filter((_, idx) => idx !== i))}
              />
            )}

            <TextField
              label="Notas"
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
              fullWidth
              multiline
              minRows={2}
            />

            <SaleTotalsSummary
              subtotal={totals.subtotal}
              discounts={totals.discounts}
              total={totals.total}
              paymentsSum={paymentsSum}
              paymentsPending={paymentsPending}
            />

            {error && (
              <Typography variant="body2" color="error">{error}</Typography>
            )}
          </Stack>
        )}
      </DialogContent>
      <DialogActions>
        <Button onClick={onClose} disabled={saving}>Cancelar</Button>
        <Button variant="contained" onClick={handleSave} disabled={!canSave}>
          {saving ? 'Guardando...' : 'Guardar cambios'}
        </Button>
      </DialogActions>
    </Dialog>
  );
}
