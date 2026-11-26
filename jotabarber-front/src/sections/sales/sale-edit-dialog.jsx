import { useState, useEffect, useMemo } from 'react';

import Box from '@mui/material/Box';
import Chip from '@mui/material/Chip';
import Stack from '@mui/material/Stack';
import Button from '@mui/material/Button';
import Dialog from '@mui/material/Dialog';
import Divider from '@mui/material/Divider';
import Typography from '@mui/material/Typography';
import IconButton from '@mui/material/IconButton';
import DialogTitle from '@mui/material/DialogTitle';
import DialogActions from '@mui/material/DialogActions';
import DialogContent from '@mui/material/DialogContent';
import { Autocomplete, MenuItem, Skeleton, TextField } from '@mui/material';

import axios, { endpoints } from 'src/utils/axios';
import { salesApi } from 'src/actions/sales';
import { Iconify } from 'src/components/iconify';

const money = (v) => `S/ ${Number(v ?? 0).toFixed(2)}`;

const lineTotal = (qty, price, discount) => Number(qty || 0) * Number(price || 0) - Number(discount || 0);

function RowShell({ children, onRemove }) {
  return (
    <Stack direction="row" spacing={1} alignItems="flex-start" sx={{ p: 1.5, border: '1px solid', borderColor: 'divider', borderRadius: 1.5 }}>
      <Box sx={{ flexGrow: 1 }}>{children}</Box>
      <IconButton size="small" color="error" onClick={onRemove} sx={{ mt: 0.5 }}>
        <Iconify icon="mingcute:delete-2-line" />
      </IconButton>
    </Stack>
  );
}

export function SaleEditDialog({ open, sale, onClose, onSaved }) {
  const [detail, setDetail] = useState(null);
  const [catalog, setCatalog] = useState(null);
  const [loading, setLoading] = useState(false);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  const [serviceRows, setServiceRows] = useState([]);
  const [productRows, setProductRows] = useState([]);
  const [notes, setNotes] = useState('');
  const [paymentMethodId, setPaymentMethodId] = useState(null);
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
      salesApi.getById(sale.id),
      axios.get(endpoints.pos.bootstrap),
    ])
      .then(([saleRes, bootRes]) => {
        const d = saleRes?.data?.data || saleRes?.data || null;
        const b = bootRes?.data?.data || bootRes?.data || {};
        setDetail(d);
        setCatalog({ services: b.services || [], products: b.products || [], employees: b.employees || [], paymentMethods: b.payment_methods || [] });
        setPaymentMethods(b.payment_methods || []);
        setPaymentMethodId(d?.payments?.[0]?.payment_method_id ?? null);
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
  }, [open, sale]);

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

  const paid = Number(detail?.paid_amount || 0);
  const belowPaid = paid > 0 && totals.total < paid - 0.001;
  const canSave = !loading && !saving && serviceRows.length + productRows.length > 0 && !belowPaid;

  const handleSave = async () => {
    setSaving(true);
    setError('');
    try {
      await salesApi.update(sale.id, {
        notes: notes || null,
        payment_method_id: paymentMethodId || null,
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

  const updateServiceRow = (i, patch) => setServiceRows((rows) => rows.map((r, idx) => (idx === i ? { ...r, ...patch } : r)));
  const updateProductRow = (i, patch) => setProductRows((rows) => rows.map((r, idx) => (idx === i ? { ...r, ...patch } : r)));

  return (
    <Dialog open={open} onClose={() => !saving && onClose?.()} maxWidth="md" fullWidth>
      <DialogTitle>Editar venta {sale?.number ? `- ${sale.number}` : ''}</DialogTitle>
      <DialogContent dividers>
        {loading ? (
          <Stack spacing={1}>
            {[...Array(4)].map((_, i) => <Skeleton key={i} variant="rounded" height={48} />)}
          </Stack>
        ) : (
          <Stack spacing={2.5}>
            {paid > 0 && (
              <Chip
                size="small"
                color="warning"
                variant="outlined"
                label={`Ya cobrado: ${money(paid)} — el nuevo total no puede ser menor`}
              />
            )}

            <Box>
              <Stack direction="row" justifyContent="space-between" alignItems="center" sx={{ mb: 1 }}>
                <Typography variant="subtitle2">Servicios</Typography>
                <Button
                  size="small"
                  startIcon={<Iconify icon="mingcute:add-line" />}
                  onClick={() => setServiceRows((rows) => [...rows, { service_id: null, barber_id: null, quantity: 1, discount_amount: 0 }])}
                >
                  Agregar
                </Button>
              </Stack>
              <Stack spacing={1}>
                {serviceRows.map((row, i) => {
                  const svc = services.find((s) => s.id === row.service_id);
                  return (
                    <RowShell key={i} onRemove={() => setServiceRows((rows) => rows.filter((_, idx) => idx !== i))}>
                      <Stack direction={{ xs: 'column', sm: 'row' }} spacing={1}>
                        <Autocomplete
                          size="small"
                          sx={{ flexGrow: 2 }}
                          options={services}
                          getOptionLabel={(o) => (o ? `${o.name} — ${money(o.price)}` : '')}
                          value={svc || null}
                          onChange={(e, v) => updateServiceRow(i, { service_id: v?.id ?? null })}
                          renderInput={(params) => <TextField {...params} label="Servicio" />}
                        />
                        <Autocomplete
                          size="small"
                          sx={{ flexGrow: 2 }}
                          options={employees}
                          getOptionLabel={(o) => (o ? `${o.first_name} ${o.last_name}` : '')}
                          value={employees.find((e) => e.id === row.barber_id) || null}
                          onChange={(e, v) => updateServiceRow(i, { barber_id: v?.id ?? null })}
                          renderInput={(params) => <TextField {...params} label="Barbero" />}
                        />
                        <TextField
                          size="small"
                          type="number"
                          label="Cant."
                          sx={{ width: { xs: '100%', sm: 80 } }}
                          value={row.quantity}
                          onChange={(e) => updateServiceRow(i, { quantity: e.target.value })}
                          inputProps={{ min: 1 }}
                        />
                        <TextField
                          size="small"
                          type="number"
                          label="Desc."
                          sx={{ width: { xs: '100%', sm: 100 } }}
                          value={row.discount_amount}
                          onChange={(e) => updateServiceRow(i, { discount_amount: e.target.value })}
                          inputProps={{ min: 0, step: '0.01' }}
                        />
                      </Stack>
                      <Typography variant="caption" color="text.secondary" sx={{ display: 'block', mt: 0.5 }}>
                        {svc ? money(lineTotal(row.quantity, svc.price, row.discount_amount)) : '-'}
                      </Typography>
                    </RowShell>
                  );
                })}
                {serviceRows.length === 0 && (
                  <Typography variant="body2" color="text.secondary">Sin servicios.</Typography>
                )}
              </Stack>
            </Box>

            <Divider />

            <Box>
              <Stack direction="row" justifyContent="space-between" alignItems="center" sx={{ mb: 1 }}>
                <Typography variant="subtitle2">Productos</Typography>
                <Button
                  size="small"
                  startIcon={<Iconify icon="mingcute:add-line" />}
                  onClick={() => setProductRows((rows) => [...rows, { product_id: null, quantity: 1, discount_amount: 0 }])}
                >
                  Agregar
                </Button>
              </Stack>
              <Stack spacing={1}>
                {productRows.map((row, i) => {
                  const prod = products.find((p) => p.id === row.product_id);
                  return (
                    <RowShell key={i} onRemove={() => setProductRows((rows) => rows.filter((_, idx) => idx !== i))}>
                      <Stack direction={{ xs: 'column', sm: 'row' }} spacing={1}>
                        <Autocomplete
                          size="small"
                          sx={{ flexGrow: 2 }}
                          options={products}
                          getOptionLabel={(o) => (o ? `${o.name} — ${money(o.price)} (stock: ${o.stock ?? '-'})` : '')}
                          value={prod || null}
                          onChange={(e, v) => updateProductRow(i, { product_id: v?.id ?? null })}
                          renderInput={(params) => <TextField {...params} label="Producto" />}
                        />
                        <TextField
                          size="small"
                          type="number"
                          label="Cant."
                          sx={{ width: { xs: '100%', sm: 80 } }}
                          value={row.quantity}
                          onChange={(e) => updateProductRow(i, { quantity: e.target.value })}
                          inputProps={{ min: 1 }}
                        />
                        <TextField
                          size="small"
                          type="number"
                          label="Desc."
                          sx={{ width: { xs: '100%', sm: 100 } }}
                          value={row.discount_amount}
                          onChange={(e) => updateProductRow(i, { discount_amount: e.target.value })}
                          inputProps={{ min: 0, step: '0.01' }}
                        />
                      </Stack>
                      <Typography variant="caption" color="text.secondary" sx={{ display: 'block', mt: 0.5 }}>
                        {prod ? money(lineTotal(row.quantity, prod.price, row.discount_amount)) : '-'}
                      </Typography>
                    </RowShell>
                  );
                })}
                {productRows.length === 0 && (
                  <Typography variant="body2" color="text.secondary">Sin productos.</Typography>
                )}
              </Stack>
            </Box>

            {(detail?.payments || []).length > 0 && paymentMethods.length > 0 && (
              <TextField
                select
                size="small"
                label="Método de pago"
                value={paymentMethodId ?? ''}
                onChange={(e) => setPaymentMethodId(e.target.value ? Number(e.target.value) : null)}
                fullWidth
                helperText={(detail.payments || []).length > 1 ? 'Se aplicará a todos los pagos de la venta' : undefined}
              >
                {paymentMethods.map((m) => (
                  <MenuItem key={m.id} value={m.id}>{m.name}</MenuItem>
                ))}
              </TextField>
            )}

            <TextField
              label="Notas"
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
              fullWidth
              multiline
              minRows={2}
            />

            <Divider />

            <Stack spacing={0.5}>
              <Stack direction="row" justifyContent="space-between">
                <Typography variant="body2" color="text.secondary">Subtotal</Typography>
                <Typography variant="body2">{money(totals.subtotal)}</Typography>
              </Stack>
              <Stack direction="row" justifyContent="space-between">
                <Typography variant="body2" color="text.secondary">Descuento</Typography>
                <Typography variant="body2">{money(totals.discounts)}</Typography>
              </Stack>
              <Stack direction="row" justifyContent="space-between">
                <Typography variant="subtitle1">Total</Typography>
                <Typography variant="subtitle1" color={belowPaid ? 'error' : 'primary'}>
                  {money(totals.total)}
                </Typography>
              </Stack>
            </Stack>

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
