import Card from '@mui/material/Card';
import Stack from '@mui/material/Stack';
import Typography from '@mui/material/Typography';

import { formatMoney } from '../utils/sale-utils';

const kpiCardSx = { p: 3, flex: '1 1 160px' };

export function SalesKpiCards({ totalSales, todaySales, methodTotals, sales }) {
  const activeCount = sales.filter((s) => s.status !== 'CANCELLED').length;
  return (
    <Stack direction="row" flexWrap="wrap" spacing={2} sx={{ mb: 3 }}>
      <Card sx={{ ...kpiCardSx, bgcolor: '#dcfce7', color: '#166534' }}>
        <Typography variant="subtitle2" sx={{ opacity: 0.72 }}>Cobrado Efectivo</Typography>
        <Typography variant="h5">{formatMoney(methodTotals.CASH)}</Typography>
      </Card>
      <Card sx={{ ...kpiCardSx, bgcolor: '#ede9fe', color: '#6d28d9' }}>
        <Typography variant="subtitle2" sx={{ opacity: 0.72 }}>Cobrado Yape</Typography>
        <Typography variant="h5">{formatMoney(methodTotals.YAPE)}</Typography>
      </Card>
      <Card sx={{ ...kpiCardSx, bgcolor: 'primary.light', color: 'primary.contrastText' }}>
        <Typography variant="subtitle2" sx={{ opacity: 0.72 }}>Total Ventas</Typography>
        <Typography variant="h4">{formatMoney(totalSales)}</Typography>
      </Card>
      <Card sx={{ ...kpiCardSx, bgcolor: 'success.light', color: 'success.contrastText' }}>
        <Typography variant="subtitle2" sx={{ opacity: 0.72 }}>Ventas Hoy</Typography>
        <Typography variant="h4">{formatMoney(todaySales)}</Typography>
      </Card>
      <Card sx={kpiCardSx}>
        <Typography variant="subtitle2" color="text.secondary">Total Registros</Typography>
        <Typography variant="h4">{activeCount}</Typography>
      </Card>
    </Stack>
  );
}
