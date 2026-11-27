import Card from '@mui/material/Card';
import Chip from '@mui/material/Chip';
import Stack from '@mui/material/Stack';
import Table from '@mui/material/Table';
import Button from '@mui/material/Button';
import TableRow from '@mui/material/TableRow';
import Skeleton from '@mui/material/Skeleton';
import TableBody from '@mui/material/TableBody';
import TableCell from '@mui/material/TableCell';
import Typography from '@mui/material/Typography';
import TableContainer from '@mui/material/TableContainer';

import { paths } from 'src/routes/paths';
import { useRouter } from 'src/routes/hooks';

import { Iconify } from 'src/components/iconify';
import { Scrollbar } from 'src/components/scrollbar';

export function ConfirmedAppointmentsCard({ appointments, loading }) {
  const router = useRouter();

  return (
    <Card sx={{ mb: 3 }}>
      <Stack direction="row" alignItems="center" justifyContent="space-between" sx={{ px: 3, pt: 2.5 }}>
        <Typography variant="subtitle1" fontWeight={600}>
          Citas por atender hoy
        </Typography>
        <Chip
          size="small"
          color="info"
          variant="outlined"
          label={`${appointments.length} pendiente${appointments.length === 1 ? '' : 's'}`}
        />
      </Stack>
      {loading ? (
        <Stack spacing={1} sx={{ p: 3 }}>
          {[...Array(2)].map((_, i) => <Skeleton key={i} variant="rounded" height={44} />)}
        </Stack>
      ) : appointments.length === 0 ? (
        <Typography variant="body2" color="text.secondary" sx={{ px: 3, pb: 2.5 }}>
          No hay citas confirmadas para hoy.
        </Typography>
      ) : (
        <Scrollbar>
          <TableContainer sx={{ overflow: 'unset' }}>
            <Table sx={{ minWidth: 640 }}>
              <TableBody>
                {appointments.map((appt) => (
                  <TableRow key={appt.id} hover>
                    <TableCell sx={{ width: 90 }}>
                      <Typography variant="body2" fontWeight={600}>
                        {appt.starts_local?.split(' ')[1] || '-'}
                      </Typography>
                      <Typography variant="caption" color="text.secondary">
                        {appt.starts_local?.split(' ')[0]?.split('-').reverse().join('/')}
                      </Typography>
                    </TableCell>
                    <TableCell>
                      <Typography variant="body2" fontWeight={600}>
                        {appt.customer_first_name} {appt.customer_last_name}
                      </Typography>
                      <Typography variant="caption" color="text.secondary">
                        {appt.customer_phone || '-'}
                      </Typography>
                    </TableCell>
                    <TableCell>
                      <Typography variant="body2">
                        {appt.barber_first_name} {appt.barber_last_name}
                      </Typography>
                    </TableCell>
                    <TableCell align="right">
                      <Button
                        size="small"
                        variant="contained"
                        startIcon={<Iconify icon="mingcute:scissors-line" />}
                        onClick={() => router.push(`${paths.dashboard.sales.serviceRegistration}?appointment=${appt.id}`)}
                      >
                        Atender
                      </Button>
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </TableContainer>
        </Scrollbar>
      )}
    </Card>
  );
}
