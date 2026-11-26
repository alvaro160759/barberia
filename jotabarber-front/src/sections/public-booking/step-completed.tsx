import type { Dayjs } from 'dayjs';
import type {
  PublicBarber,
  PublicBranch,
  PublicService,
  CreatedAppointment,
} from 'src/hooks/use-public-booking';

import dayjs from 'dayjs';
import 'dayjs/locale/es';
import { QRCodeSVG } from 'qrcode.react';

import Box from '@mui/material/Box';
import Button from '@mui/material/Button';
import Card from '@mui/material/Card';
import Chip from '@mui/material/Chip';
import Typography from '@mui/material/Typography';
import CardContent from '@mui/material/CardContent';

import { Iconify } from 'src/components/iconify';

interface CompletedStepProps {
  appointmentData: CreatedAppointment | null;
  branch?: PublicBranch;
  barber?: PublicBarber;
  services?: PublicService[];
  selectedServiceIds?: number[];
  date?: string | Dayjs;
  time?: string;
  onReset: () => void;
}

export function CompletedStep({
  appointmentData,
  branch,
  barber,
  services = [],
  selectedServiceIds = [],
  date,
  time,
  onReset,
}: CompletedStepProps) {
  const qrValue = appointmentData ? JSON.stringify({
    id: appointmentData.id,
    code: appointmentData.code || appointmentData.id
  }) : '';

  const selectedServices = services.filter((service) =>
    selectedServiceIds.includes(Number(service.id))
  );
  const formattedDate = date ? dayjs(date).locale('es').format('ddd DD/MM/YYYY') : null;

  const summaryRows = [
    { icon: 'solar:buildings-2-bold-duotone', label: 'Sede', value: branch?.name },
    { icon: 'solar:user-bold-duotone', label: 'Barbero', value: barber ? `${barber.first_name} ${barber.last_name}` : null },
    { icon: 'solar:calendar-mark-bold-duotone', label: 'Fecha', value: formattedDate },
    { icon: 'solar:clock-circle-bold-duotone', label: 'Horario', value: time },
  ].filter((row) => row.value);

  return (
    <Box
      gap={3}
      display="flex"
      flex="1 1 auto"
      alignItems="center"
      flexDirection="column"
      justifyContent="center"
      sx={{ borderRadius: 2, bgcolor: '#141414', color: 'grey.200', p: { xs: 3, sm: 5 } }}
    >
      <Box
        sx={{
          width: 88,
          height: 88,
          borderRadius: '50%',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          color: '#FACC15',
          bgcolor: 'rgba(250, 204, 21, 0.12)',
        }}
      >
        <Iconify icon="solar:check-circle-bold" width={56} />
      </Box>

      <Box sx={{ textAlign: 'center' }}>
        <Typography variant="h5" sx={{ fontWeight: 800, letterSpacing: -0.3, color: 'common.white' }}>
          ¡Reserva creada!
        </Typography>
        <Typography variant="body1" sx={{ mt: 0.5, color: 'grey.400' }}>
          Tu código de reserva es
        </Typography>
        <Chip
          label={appointmentData?.id}
          sx={{ mt: 1, fontWeight: 700, fontSize: 16, px: 1, bgcolor: '#FACC15', color: '#111111' }}
        />
      </Box>

      <Card sx={{ width: '100%', maxWidth: 420, borderRadius: 2 }}>
        <CardContent>
          <Typography variant="subtitle2" sx={{ fontWeight: 700, mb: 1.5 }}>
            Resumen de tu reserva
          </Typography>
          {summaryRows.map((row) => (
            <Box key={row.label} display="flex" alignItems="center" sx={{ mb: 1 }}>
              <Iconify icon={row.icon} width={18} sx={{ mr: 1.25, color: 'text.secondary', flexShrink: 0 }} />
              <Typography variant="body2" color="text.secondary" sx={{ minWidth: 90 }}>
                {row.label}:
              </Typography>
              <Typography variant="body2" sx={{ fontWeight: 600 }}>
                {row.value}
              </Typography>
            </Box>
          ))}
          {selectedServices.length > 0 && (
            <Box sx={{ mt: 1.5, pt: 1.5, borderTop: (theme: any) => `dashed 1px ${theme.vars.palette.divider}` }}>
              <Box display="flex" alignItems="center" sx={{ mb: 0.5 }}>
                <Iconify icon="solar:scissors-bold-duotone" width={18} sx={{ mr: 1.25, color: 'text.secondary' }} />
                <Typography variant="body2" color="text.secondary">
                  Servicios:
                </Typography>
              </Box>
              {selectedServices.map((service) => (
                <Typography key={service.id} variant="body2" sx={{ fontWeight: 600, pl: 4.5 }}>
                  • {service.name}
                </Typography>
              ))}
              <Typography variant="caption" color="text.secondary" sx={{ pl: 4.5, display: 'block', mt: 0.5 }}>
                Duración aproximada: 60 min
              </Typography>
            </Box>
          )}
        </CardContent>
      </Card>

      {appointmentData && (
        <Box sx={{ p: 1.5, bgcolor: 'common.white', borderRadius: 2, boxShadow: 2 }}>
          <QRCodeSVG value={qrValue} size={150} />
        </Box>
      )}

      <Box display="flex" alignItems="center" gap={0.75} sx={{ color: 'grey.400' }}>
        <Iconify icon="solar:qr-code-bold" width={18} />
        <Typography variant="body2">
          Escanea este código QR en la sucursal para validar tu reserva
        </Typography>
      </Box>

      <Typography variant="body1" sx={{ fontWeight: 700, color: 'common.white', textAlign: 'center' }}>
        ¡Gracias por tu reserva! Te esperamos.
      </Typography>

      <Button
        variant="contained"
        onClick={onReset}
        startIcon={<Iconify icon="solar:restart-bold" />}
        sx={{
          borderRadius: 1.5,
          px: 3,
          bgcolor: '#FACC15',
          color: '#111111',
          '&:hover': { bgcolor: '#EAB308' },
        }}
      >
        Nueva Reserva
      </Button>
    </Box>
  );
}
