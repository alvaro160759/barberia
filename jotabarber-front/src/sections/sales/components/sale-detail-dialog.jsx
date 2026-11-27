import Box from '@mui/material/Box';
import Chip from '@mui/material/Chip';
import Grid from '@mui/material/Grid';
import Stack from '@mui/material/Stack';
import Table from '@mui/material/Table';
import Button from '@mui/material/Button';
import Dialog from '@mui/material/Dialog';
import Divider from '@mui/material/Divider';
import TableRow from '@mui/material/TableRow';
import Skeleton from '@mui/material/Skeleton';
import TableBody from '@mui/material/TableBody';
import TableCell from '@mui/material/TableCell';
import TableHead from '@mui/material/TableHead';
import Typography from '@mui/material/Typography';
import IconButton from '@mui/material/IconButton';
import DialogTitle from '@mui/material/DialogTitle';
import DialogActions from '@mui/material/DialogActions';
import DialogContent from '@mui/material/DialogContent';
import TableContainer from '@mui/material/TableContainer';

import { Iconify } from 'src/components/iconify';

import { formatDate, methodIcon, formatMoney, getBarberName, STATUS_LABELS, getCustomerName } from '../utils/sale-utils';

const InfoCard = ({ label, children }) => (
  <Box sx={{ p: 1.5, borderRadius: 1.5, bgcolor: 'action.hover', height: '100%' }}>
    <Typography variant="caption" color="text.secondary">{label}</Typography>
    {children}
  </Box>
);

export function SaleDetailDialog({ open, sale, detail, loading, onClose }) {
  return (
    <Dialog open={open} onClose={onClose} maxWidth="md" fullWidth>
      <DialogTitle sx={{ pr: 6 }}>
        <Stack direction="row" alignItems="center" spacing={1.5}>
          <Typography variant="h6">Venta {sale?.id ? `N° ${sale.id}` : ''}</Typography>
          {detail && (
            <Chip
              size="small"
              label={STATUS_LABELS[detail.status] || detail.status}
              color={detail.status === 'CONFIRMED' ? 'success' : detail.status === 'CANCELLED' ? 'error' : 'default'}
              variant="outlined"
            />
          )}
        </Stack>
        <IconButton aria-label="close" onClick={onClose} sx={{ position: 'absolute', right: 12, top: 12 }}>
          <Iconify icon="mingcute:close-line" />
        </IconButton>
      </DialogTitle>
      <DialogContent dividers>
        {loading ? (
          <Stack spacing={1}>
            {[...Array(5)].map((_, i) => <Skeleton key={i} variant="rounded" height={40} />)}
          </Stack>
        ) : detail ? (
          <Stack spacing={3}>
            {/* Información general */}
            <Grid container spacing={2}>
              <Grid item xs={12} sm={4}>
                <InfoCard label="Cliente">
                  <Typography variant="subtitle2" noWrap>{getCustomerName(detail)}</Typography>
                  {detail.customer_document && (
                    <Typography variant="caption" color="text.secondary">DNI: {detail.customer_document}</Typography>
                  )}
                </InfoCard>
              </Grid>
              <Grid item xs={12} sm={4}>
                <InfoCard label="Barbero(s)">
                  {(detail.barbers || []).length > 0 ? (
                    detail.barbers.map((b) => (
                      <Typography key={b.id} variant="subtitle2" noWrap>{b.name}</Typography>
                    ))
                  ) : (
                    <Typography variant="subtitle2">-</Typography>
                  )}
                </InfoCard>
              </Grid>
              <Grid item xs={12} sm={4}>
                <InfoCard label="Fecha">
                  <Typography variant="subtitle2">{formatDate(detail.sold_at_local || detail.sold_at)}</Typography>
                </InfoCard>
              </Grid>
            </Grid>

            {/* Items */}
            {[...(detail.services || []), ...(detail.products || [])].length > 0 && (
              <Box>
                <Typography variant="subtitle2" sx={{ mb: 1 }}>Items</Typography>
                <TableContainer sx={{ border: 1, borderColor: 'divider', borderRadius: 1.5 }}>
                  <Table size="small">
                    <TableHead>
                      <TableRow>
                        <TableCell>Item</TableCell>
                        <TableCell>Barbero</TableCell>
                        <TableCell align="center">Cant.</TableCell>
                        <TableCell align="right">P. Unit.</TableCell>
                        <TableCell align="right">Descuento</TableCell>
                        <TableCell align="right">Total</TableCell>
                      </TableRow>
                    </TableHead>
                    <TableBody>
                      {(detail.services || []).map((s) => (
                        <TableRow key={`s-${s.id}`} hover>
                          <TableCell>
                            <Typography variant="body2" fontWeight={600}>{s.service_name}</Typography>
                            <Typography variant="caption" color="text.secondary">Servicio</Typography>
                          </TableCell>
                          <TableCell>{getBarberName(s)}</TableCell>
                          <TableCell align="center">{s.quantity}</TableCell>
                          <TableCell align="right">{formatMoney(s.unit_price)}</TableCell>
                          <TableCell align="right">{Number(s.discount_amount) > 0 ? `-${formatMoney(s.discount_amount)}` : '-'}</TableCell>
                          <TableCell align="right" fontWeight={600}>{formatMoney(s.net_amount)}</TableCell>
                        </TableRow>
                      ))}
                      {(detail.products || []).map((p) => (
                        <TableRow key={`p-${p.id}`} hover>
                          <TableCell>
                            <Typography variant="body2" fontWeight={600}>{p.product_name}</Typography>
                            <Typography variant="caption" color="text.secondary">Producto</Typography>
                          </TableCell>
                          <TableCell>-</TableCell>
                          <TableCell align="center">{p.quantity}</TableCell>
                          <TableCell align="right">{formatMoney(p.unit_price)}</TableCell>
                          <TableCell align="right">{Number(p.discount_amount) > 0 ? `-${formatMoney(p.discount_amount)}` : '-'}</TableCell>
                          <TableCell align="right" fontWeight={600}>{formatMoney(p.net_amount)}</TableCell>
                        </TableRow>
                      ))}
                    </TableBody>
                  </Table>
                </TableContainer>
              </Box>
            )}

            {/* Pagos */}
            {(detail.payments || []).length > 0 && (
              <Box>
                <Typography variant="subtitle2" sx={{ mb: 1 }}>Pagos</Typography>
                <Stack spacing={1}>
                  {detail.payments.map((p) => {
                    const icon = methodIcon({ code: p.method_code, name: p.method_name });
                    return (
                      <Stack
                        key={p.id}
                        direction="row"
                        alignItems="center"
                        spacing={1.5}
                        sx={{ p: 1.5, borderRadius: 1.5, border: 1, borderColor: 'divider' }}
                      >
                        {icon && (
                          <Box
                            component="img"
                            src={icon.src}
                            alt={p.method_name}
                            sx={{ height: icon.height, width: 'auto', flexShrink: 0, objectFit: 'contain' }}
                          />
                        )}
                        <Box sx={{ flexGrow: 1 }}>
                          <Typography variant="body2" fontWeight={600}>{p.method_name || `Pago #${p.id}`}</Typography>
                          <Typography variant="caption" color="text.secondary">{formatDate(p.paid_at_local || p.paid_at)}</Typography>
                        </Box>
                        <Typography variant="subtitle2">{formatMoney(Number(p.amount) + Number(p.tip_amount || 0))}</Typography>
                      </Stack>
                    );
                  })}
                </Stack>
              </Box>
            )}

            {/* Totales */}
            <Box sx={{ ml: 'auto', maxWidth: 320, width: '100%' }}>
              <Stack spacing={1}>
                <Stack direction="row" justifyContent="space-between">
                  <Typography variant="body2" color="text.secondary">Subtotal</Typography>
                  <Typography variant="body2">{formatMoney(detail.subtotal_amount)}</Typography>
                </Stack>
                <Stack direction="row" justifyContent="space-between">
                  <Typography variant="body2" color="text.secondary">Descuento</Typography>
                  <Typography variant="body2">{Number(detail.discount_amount) > 0 ? `-${formatMoney(detail.discount_amount)}` : formatMoney(0)}</Typography>
                </Stack>
                <Divider />
                <Stack direction="row" justifyContent="space-between">
                  <Typography variant="subtitle1" fontWeight={700}>Total</Typography>
                  <Typography variant="subtitle1" fontWeight={700} color="primary">{formatMoney(detail.total_amount)}</Typography>
                </Stack>
                <Stack direction="row" justifyContent="space-between">
                  <Typography variant="body2" color="success.main">Pagado</Typography>
                  <Typography variant="body2" color="success.main">{formatMoney(detail.paid_amount)}</Typography>
                </Stack>
                {Number(detail.pending_amount) > 0.004 && (
                  <Stack direction="row" justifyContent="space-between">
                    <Typography variant="body2" color="warning.main">Pendiente</Typography>
                    <Typography variant="body2" color="warning.main">{formatMoney(detail.pending_amount)}</Typography>
                  </Stack>
                )}
              </Stack>
            </Box>
          </Stack>
        ) : (
          <Typography variant="body2" color="text.secondary">No se pudo cargar el detalle.</Typography>
        )}
      </DialogContent>
      <DialogActions>
        <Button onClick={onClose}>Cerrar</Button>
      </DialogActions>
    </Dialog>
  );
}
