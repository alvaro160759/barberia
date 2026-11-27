import Stack from '@mui/material/Stack';
import Divider from '@mui/material/Divider';
import Typography from '@mui/material/Typography';

import { money } from '../utils/sale-utils';

export function SaleTotalsSummary({ subtotal, discounts, total, paymentsSum, paymentsPending }) {
  return (
    <Stack spacing={0.5}>
      <Stack direction="row" justifyContent="space-between">
        <Typography variant="body2" color="text.secondary">Subtotal</Typography>
        <Typography variant="body2">{money(subtotal)}</Typography>
      </Stack>
      <Stack direction="row" justifyContent="space-between">
        <Typography variant="body2" color="text.secondary">Descuento</Typography>
        <Typography variant="body2">{money(discounts)}</Typography>
      </Stack>
      <Stack direction="row" justifyContent="space-between">
        <Typography variant="subtitle1">Total</Typography>
        <Typography variant="subtitle1" color="primary">
          {money(total)}
        </Typography>
      </Stack>
      {paymentsSum !== undefined && (
        <Stack direction="row" justifyContent="space-between">
          <Typography variant="body2" color="text.secondary">Pagos</Typography>
          <Typography variant="body2">{money(paymentsSum)}</Typography>
        </Stack>
      )}
      {paymentsPending > 0.005 && (
        <Stack direction="row" justifyContent="space-between">
          <Typography variant="body2" color="warning.main">Pendiente</Typography>
          <Typography variant="body2" color="warning.main">{money(paymentsPending)}</Typography>
        </Stack>
      )}
      <Divider sx={{ mt: 0.5 }} />
    </Stack>
  );
}
