import { useSearchParams } from 'react-router-dom';
import { useRef, useState, useEffect, useCallback } from 'react';

import { Box, Chip, Grid, Stack, Container, Typography } from '@mui/material';

import { paths } from 'src/routes/paths';
import { useRouter } from 'src/routes/hooks';

import { useServices } from 'src/hooks/use-services';
import { useProducts } from 'src/hooks/use-products';
import { useEmployees } from 'src/hooks/use-employees';
import { useCustomers } from 'src/hooks/use-customers';
import { usePosBootstrap } from 'src/hooks/use-pos-bootstrap';

import { salesApi } from 'src/actions/sales';
import { employeesApi } from 'src/actions/employees';
import { appointmentsApi } from 'src/actions/appointments';

import { toast } from 'src/components/snackbar';
import { useSettingsContext } from 'src/components/settings';
import { CustomBreadcrumbs } from 'src/components/custom-breadcrumbs';

import { ClientSelectionCard } from './components/client-selection-card';
import { BarberSelectionCard } from './components/barber-selection-card';
import { ServiceSelectionCard } from './components/service-selection-card';
import { AppointmentPickerCard } from './components/appointment-picker-card';
import { computeSaleTotal, filterPosPaymentMethods } from './utils/sale-utils';
import { buildSalePayload, resolveCustomerId } from './utils/build-sale-payload';

export function ServiceRegistrationView() {
  const settings = useSettingsContext();
  const router = useRouter();
  const [searchParams] = useSearchParams();
  const appointmentParam = searchParams.get('appointment');
  const autoLoadedRef = useRef(false);
  const { services, loading: servicesLoading, fetchServices, setServices } = useServices();
  const { products, loading: productsLoading, fetchProducts, setProducts } = useProducts();
  const { employees, loading: employeesLoading, setEmployees } = useEmployees();
  const { customers, createCustomer, setCustomers } = useCustomers();
  const { data: posData, loading: bootstrapping, loadBootstrap } = usePosBootstrap();
  const [paymentMethods, setPaymentMethods] = useState([]);
  const [registering, setRegistering] = useState(false);
  const [confirmedAppointments, setConfirmedAppointments] = useState([]);
  const [selectedAppointment, setSelectedAppointment] = useState(null);

  const [selectedClient, setSelectedClient] = useState(null);
  const [selectedBarber, setSelectedBarber] = useState(null);
  const [selectedItem, setSelectedItem] = useState(null);
  const [addedItems, setAddedItems] = useState([]);
  const [clientSearch, setClientSearch] = useState('');
  const [discountPercent, setDiscountPercent] = useState(0);
  const [discountAmount, setDiscountAmount] = useState(0);
  const [paymentRows, setPaymentRows] = useState([{ methodId: null, amount: '' }]);
  const [saleDate, setSaleDate] = useState(new Date().toISOString().split('T')[0]);
  const [notes, setNotes] = useState('');

  useEffect(() => {
    loadBootstrap();
  }, [loadBootstrap]);

  // Distribuir el bootstrap del POS en los hooks de catálogo
  useEffect(() => {
    if (!posData) return;
    setServices(Array.isArray(posData.services) ? posData.services : []);
    setProducts(Array.isArray(posData.products) ? posData.products : []);
    setEmployees(Array.isArray(posData.employees) ? posData.employees : []);
    setCustomers(Array.isArray(posData.customers) ? posData.customers : []);
    setPaymentMethods(Array.isArray(posData.payment_methods) ? posData.payment_methods : []);
    setConfirmedAppointments(Array.isArray(posData.appointments) ? posData.appointments : []);
  }, [posData, setServices, setProducts, setEmployees, setCustomers]);

  // Solo métodos de pago disponibles para el POS (Efectivo y Yape)
  const posPaymentMethods = filterPosPaymentMethods(paymentMethods);

  // Total de la venta (misma lógica de descuento que el card)
  const saleTotal = computeSaleTotal(addedItems, discountPercent, discountAmount);

  // Autocompletar el monto cuando hay un solo método de pago
  useEffect(() => {
    setPaymentRows((rows) =>
      rows.length === 1 ? [{ ...rows[0], amount: Number(saleTotal.toFixed(2)) }] : rows
    );
  }, [saleTotal]);

  // Seleccionar método por defecto cuando cargan los métodos de pago
  useEffect(() => {
    if (posPaymentMethods.length === 0) return;
    setPaymentRows((rows) => {
      if (rows.length !== 1 || rows[0].methodId) return rows;
      const preferred = posPaymentMethods.find((m) => {
        const code = (m.code || '').toUpperCase();
        const name = (m.name || '').toUpperCase();
        return code === 'CASH' || name.includes('EFECTIVO');
      }) || posPaymentMethods[0];
      return [{ ...rows[0], methodId: preferred.id }];
    });
  }, [posPaymentMethods]);

  const getEmployeeName = (employee) =>
    [employee?.first_name, employee?.last_name].filter((name) => typeof name === 'string' && name).join(' ') || 'Barbero seleccionado';
  const getClientName = (client) =>
    [client?.first_name, client?.last_name].filter((name) => typeof name === 'string' && name).join(' ') || client?.full_name || 'Cliente';

  const handleSelectAppointment = useCallback(async (appointment) => {
    setSelectedAppointment(appointment);
    if (!appointment) return;

    try {
      const response = await appointmentsApi.getAppointment(appointment.id);
      const detail = response.data?.data || response.data;
      if (!detail) return;

      setSelectedClient({
        id: detail.customer_id,
        first_name: detail.customer_first_name || '',
        last_name: detail.customer_last_name || '',
        phone: detail.customer_phone || null,
        email: detail.customer_email || null,
      });

      let barber = employees.find((emp) => Number(emp.id) === Number(detail.barber_id));
      if (!barber && detail.barber_id) {
        try {
          const empRes = await employeesApi.getEmployee(detail.barber_id);
          barber = empRes?.data?.data || empRes?.data || null;
        } catch (err) {
          console.error('Error loading appointment barber:', err);
        }
      }
      setSelectedBarber(
        barber ||
          (detail.barber_id
            ? {
                id: detail.barber_id,
                first_name: detail.barber_first_name || '',
                last_name: detail.barber_last_name || '',
                job_type: 'BARBER',
              }
            : null)
      );
      setNotes(detail.notes || '');

      const items = (detail.services || []).map((service) => {
        const catalogService = services.find((svc) => Number(svc.id) === Number(service.service_id));
        return {
          ...(catalogService || {
            id: service.service_id,
            name: service.service_name,
            price: service.quoted_price,
          }),
          itemType: 'service',
          quantity: 1,
        };
      });
      setAddedItems(items);

      const selectedMatch = confirmedAppointments.find((appt) => Number(appt.id) === Number(appointment.id));
      setSelectedAppointment({ ...appointment, ...selectedMatch, ...(detail || {}) });
    } catch (error) {
      console.error('Error loading appointment detail:', error);
      toast.error('No se pudo cargar el detalle de la cita');
    }
  }, [confirmedAppointments, employees, services]);

  useEffect(() => {
    if (!appointmentParam || autoLoadedRef.current) return;
    if (bootstrapping || employeesLoading || servicesLoading) return;

    const match = confirmedAppointments.find(
      (appt) => Number(appt.id) === Number(appointmentParam)
    );
    autoLoadedRef.current = true;
    handleSelectAppointment(match || { id: Number(appointmentParam) });
  }, [
    appointmentParam,
    confirmedAppointments,
    bootstrapping,
    employeesLoading,
    servicesLoading,
    handleSelectAppointment,
  ]);

  const buildPayload = async () => {
    const customerId = await resolveCustomerId({ selectedClient, customers, createCustomer });
    return buildSalePayload({
      customerId,
      selectedAppointment,
      notes,
      saleDate,
      addedItems,
      selectedBarber,
      discountPercent,
      discountAmount,
    });
  };

  const handleRegisterService = async () => {
    if (addedItems.length === 0) {
      toast.warning('Agrega al menos un servicio o producto');
      return;
    }
    const hasServices = addedItems.some((i) => i.itemType !== 'product');
    if (hasServices && !selectedBarber?.id) {
      toast.warning('Selecciona un barbero para los servicios');
      return;
    }
    // Validar pagos divididos
    const validPayments = paymentRows.filter((p) => p.methodId && Number(p.amount) > 0);
    if (validPayments.length === 0) {
      toast.error('Agrega al menos un método de pago con monto');
      return;
    }
    const paidTotal = validPayments.reduce((sum, p) => sum + Number(p.amount), 0);
    if (Math.abs(paidTotal - saleTotal) > 0.01) {
      toast.error(`Los pagos (S/ ${paidTotal.toFixed(2)}) deben sumar el total (S/ ${saleTotal.toFixed(2)})`);
      return;
    }

    setRegistering(true);
    try {
      const payload = await buildPayload();
      const saleResponse = await salesApi.create(payload);
      const sale = saleResponse?.data?.data || saleResponse?.data;
      const saleId = sale?.id;
      if (!saleId) {
        toast.error('No se pudo registrar la venta');
        return;
      }

      // Registrar cada pago por separado (secuencial: el backend valida el saldo acumulado)
      await validPayments.reduce(
        (chain, payment) =>
          chain.then(() =>
            salesApi.registerPayment(saleId, {
              operation_key: crypto.randomUUID(),
              payment_method_id: payment.methodId,
              paid_at: saleDate || null,
              amount: Number(payment.amount).toFixed(2),
            })
          ),
        Promise.resolve()
      );

      toast.success(`Venta registrada correctamente (Total: S/ ${Number(sale.total_amount ?? 0).toFixed(2)})`);

      // Reset del formulario
      setAddedItems([]);
      setSelectedItem(null);
      setSelectedClient(null);
      setSelectedBarber(null);
      setSelectedAppointment(null);
      setDiscountPercent(0);
      setDiscountAmount(0);
      setPaymentRows([{ methodId: null, amount: '' }]);
      setNotes('');
    } catch (err) {
      toast.error(err?.message || 'Error al registrar la venta');
    } finally {
      setRegistering(false);
    }
  };

  const handleCancel = () => {
    router.back();
  };

  return (
    <Container maxWidth={settings.themeStretch ? false : 'xl'}>
      <CustomBreadcrumbs
        heading="Registro de Servicios"
        links={[
          { name: 'Inicio', href: paths.dashboard.root },
          { name: 'Servicios', href: paths.dashboard.maintenance.services.root },
          { name: 'Registrar servicio' },
        ]}
        sx={{ mb: { xs: 3, md: 3 } }}
      />

      {selectedAppointment && (
        <Box
          sx={{
            mb: 2,
            p: 2,
            borderRadius: 2,
            border: 1,
            borderColor: 'primary.light',
            bgcolor: 'primary.lighter',
          }}
        >
          <Stack direction={{ xs: 'column', sm: 'row' }} spacing={1} justifyContent="space-between" alignItems={{ sm: 'center' }}>
            <Box sx={{ minWidth: 0 }}>
              <Typography variant="subtitle2" color="primary.main" fontWeight={700}>
                Atendiendo cita #{selectedAppointment.id}
              </Typography>
              <Typography variant="body2" color="text.secondary" noWrap>
                Cliente: {getClientName(selectedClient)}
              </Typography>
            </Box>
            <Stack direction="row" spacing={1} flexWrap="wrap" useFlexGap>
              <Chip size="small" color="primary" label={`Barbero: ${getEmployeeName(selectedBarber)}`} />
              {selectedAppointment.starts_local && (
                <Chip size="small" variant="outlined" label={selectedAppointment.starts_local.slice(11, 16)} />
              )}
            </Stack>
          </Stack>
        </Box>
      )}

      <Grid container spacing={2} sx={{ mb: { xs: 3, md: 5 } }}>
        <Grid item xs={12} md={5}>
          <Stack spacing={2}>
            <AppointmentPickerCard
              appointments={confirmedAppointments}
              loading={bootstrapping}
              selectedAppointment={selectedAppointment}
              onSelect={handleSelectAppointment}
            />
            <ClientSelectionCard
              selectedClient={selectedClient}
              setSelectedClient={setSelectedClient}
              clientSearch={clientSearch}
              setClientSearch={setClientSearch}
            />
            <BarberSelectionCard
              employees={employees}
              loading={employeesLoading || bootstrapping}
              selectedBarber={selectedBarber}
              setSelectedBarber={setSelectedBarber}
            />
          </Stack>
        </Grid>
        <Grid item xs={12} md={7}>
          <ServiceSelectionCard
            services={services}
            servicesLoading={servicesLoading || bootstrapping}
            fetchServices={fetchServices}
            products={products}
            productsLoading={productsLoading || bootstrapping}
            fetchProducts={fetchProducts}
            addedItems={addedItems}
            setAddedItems={setAddedItems}
            selectedItem={selectedItem}
            setSelectedItem={setSelectedItem}
            discountPercent={discountPercent}
            setDiscountPercent={setDiscountPercent}
            discountAmount={discountAmount}
            setDiscountAmount={setDiscountAmount}
            onRegisterService={handleRegisterService}
            onCancel={handleCancel}
            registering={registering}
            paymentMethods={posPaymentMethods}
            paymentRows={paymentRows}
            setPaymentRows={setPaymentRows}
            saleDate={saleDate}
            setSaleDate={setSaleDate}
          />
        </Grid>
      </Grid>
    </Container>
  );
}
