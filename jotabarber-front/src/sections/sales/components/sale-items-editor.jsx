import Box from '@mui/material/Box';
import Stack from '@mui/material/Stack';
import Button from '@mui/material/Button';
import Divider from '@mui/material/Divider';
import TextField from '@mui/material/TextField';
import Typography from '@mui/material/Typography';
import IconButton from '@mui/material/IconButton';
import Autocomplete from '@mui/material/Autocomplete';

import { Iconify } from 'src/components/iconify';

import { money, lineTotal } from '../utils/sale-utils';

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

function SectionHeader({ title, onAdd }) {
  return (
    <Stack direction="row" justifyContent="space-between" alignItems="center" sx={{ mb: 1 }}>
      <Typography variant="subtitle2">{title}</Typography>
      <Button size="small" startIcon={<Iconify icon="mingcute:add-line" />} onClick={onAdd}>
        Agregar
      </Button>
    </Stack>
  );
}

export function SaleItemsEditor({ services, products, employees, serviceRows, productRows, onServiceRowsChange, onProductRowsChange }) {
  const updateServiceRow = (i, patch) =>
    onServiceRowsChange(serviceRows.map((r, idx) => (idx === i ? { ...r, ...patch } : r)));
  const updateProductRow = (i, patch) =>
    onProductRowsChange(productRows.map((r, idx) => (idx === i ? { ...r, ...patch } : r)));

  return (
    <>
      <Box>
        <SectionHeader
          title="Servicios"
          onAdd={() => onServiceRowsChange([...serviceRows, { service_id: null, barber_id: null, quantity: 1, discount_amount: 0 }])}
        />
        <Stack spacing={1}>
          {serviceRows.map((row, i) => {
            const svc = services.find((s) => s.id === row.service_id);
            return (
              <RowShell key={i} onRemove={() => onServiceRowsChange(serviceRows.filter((_, idx) => idx !== i))}>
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
        <SectionHeader
          title="Productos"
          onAdd={() => onProductRowsChange([...productRows, { product_id: null, quantity: 1, discount_amount: 0 }])}
        />
        <Stack spacing={1}>
          {productRows.map((row, i) => {
            const prod = products.find((p) => p.id === row.product_id);
            return (
              <RowShell key={i} onRemove={() => onProductRowsChange(productRows.filter((_, idx) => idx !== i))}>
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
    </>
  );
}
