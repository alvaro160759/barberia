import { Box, Stack, Button, MenuItem, TextField, Typography, IconButton } from '@mui/material';

import { Iconify } from 'src/components/iconify';

import { money, methodIcon } from '../utils/sale-utils';

export function PaymentSplit({ paymentMethods = [], rows = [], onChange, onAdd, onRemove, total = 0, saleDate, setSaleDate }) {
  const paid = rows.reduce((sum, r) => sum + (parseFloat(r.amount) || 0), 0);
  const remaining = total - paid;

  const updateRow = (index, patch) => {
    const nextRows = rows.map((r, i) => (i === index ? { ...r, ...patch } : r));
    // Evitar que la suma de pagos supere el total
    if (patch.amount !== undefined) {
      const othersPaid = nextRows.reduce((sum, r, i) => (i === index ? sum : sum + (parseFloat(r.amount) || 0)), 0);
      const maxAmount = Math.max(total - othersPaid, 0);
      const value = parseFloat(patch.amount);
      if (!Number.isNaN(value) && value > maxAmount) {
        nextRows[index] = { ...nextRows[index], amount: maxAmount.toFixed(2) };
      }
    }
    onChange(nextRows);
  };

  return (
    <Stack spacing={1.5}>
      <Stack direction="row" justifyContent="space-between" alignItems="center" spacing={1}>
        <Stack direction="row" spacing={1} alignItems="center">
          <Typography variant="subtitle2">Medios de pago</Typography>
          {setSaleDate && (
            <TextField
              type="date"
              size="small"
              label="Fecha de venta"
              value={saleDate || ''}
              onChange={(e) => setSaleDate?.(e.target.value)}
              InputLabelProps={{ shrink: true }}
              inputProps={{ max: new Date().toISOString().split('T')[0] }}
              sx={{ width: 150 }}
            />
          )}
        </Stack>
        <Button
          size="small"
          startIcon={<Iconify icon="mingcute:add-line" />}
          onClick={onAdd}
          disabled={rows.length >= paymentMethods.length}
        >
          Agregar
        </Button>
      </Stack>

      {rows.map((row, i) => {
        const usedMethodIds = rows.filter((_, idx) => idx !== i).map((r) => r.methodId).filter(Boolean);
        return (
        <Stack key={i} direction={{ xs: 'column', sm: 'row' }} spacing={1} alignItems="center">
          <TextField
            select
            size="small"
            label="Método"
            value={row.methodId ?? ''}
            onChange={(e) => updateRow(i, { methodId: e.target.value ? Number(e.target.value) : null })}
            sx={{ flexGrow: 1 }}
          >
            {paymentMethods.map((m) => {
              const icon = methodIcon(m);
              const alreadyUsed = usedMethodIds.includes(m.id);
              return (
                <MenuItem key={m.id} value={m.id} disabled={alreadyUsed}>
                  <Stack direction="row" spacing={1} alignItems="center">
                    {icon && (
                      <Box
                        component="img"
                        src={icon.src}
                        alt={m.name}
                        sx={{ height: icon.height, width: 'auto', objectFit: 'contain', flexShrink: 0 }}
                      />
                    )}
                    <span>{m.name}{alreadyUsed ? ' (ya usado)' : ''}</span>
                  </Stack>
                </MenuItem>
              );
            })}
          </TextField>
          <TextField
            size="small"
            type="number"
            label="Monto"
            value={row.amount ?? ''}
            onChange={(e) => updateRow(i, { amount: e.target.value })}
            sx={{ width: { xs: '100%', sm: 140 } }}
            inputProps={{ min: 0, max: Math.max(total - (paid - (parseFloat(row.amount) || 0)), 0), step: '0.01' }}
            error={remaining < -0.004}
            helperText={remaining < -0.004 ? 'Supera el total' : undefined}
          />
          <IconButton
            size="small"
            color="error"
            onClick={() => onRemove(i)}
            disabled={rows.length === 1}
            sx={{ alignSelf: { xs: 'flex-end', sm: 'center' } }}
          >
            <Iconify icon="mingcute:delete-2-line" width={18} />
          </IconButton>
        </Stack>
        );
      })}

      <Stack ml="auto">
        
        <Typography
          variant="body2"
          fontWeight={600}
          color={Math.abs(remaining) < 0.005 ? 'success.main' : remaining > 0 ? 'warning.main' : 'error.main'}
        >
          Pagado: {money(paid)}
        </Typography>
      </Stack>
    </Stack>
  );
}
