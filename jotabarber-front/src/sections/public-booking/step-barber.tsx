import type { PublicBarber, BookingFormValues } from 'src/hooks/use-public-booking';

import { useFormContext } from 'react-hook-form';

import Box from '@mui/material/Box';
import Paper from '@mui/material/Paper';
import Avatar from '@mui/material/Avatar';
import Typography from '@mui/material/Typography';

import { Iconify } from 'src/components/iconify';
import { CONFIG } from 'src/config-global';

import { StepLayout } from './step-layout';

interface BarberStepProps {
  barbers: PublicBarber[];
  loading: boolean;
}

export function BarberStep({ barbers, loading }: BarberStepProps) {
  const { watch, setValue, formState: { errors } } = useFormContext<BookingFormValues>();
  const selectedId = watch('stepTwo.barber_id');

  const getInitials = (barber: PublicBarber) =>
    `${barber.first_name?.[0] ?? ''}${barber.last_name?.[0] ?? ''}`.toUpperCase() || '?';

  const getAvatarSrc = (barber: PublicBarber) => {
    const avatar = barber.avatar || barber.avatar_url || barber.photo_url;
    if (!avatar) return undefined;
    return avatar.startsWith('http') ? avatar : `${CONFIG.site.serverUrl}${avatar}`;
  };

  return (
    <StepLayout
      step={2}
      title="Selecciona el barbero"
      icon="solar:user-bold-duotone"
      loading={loading}
      empty={!loading && barbers.length === 0}
      emptyMessage="No hay barberos disponibles en esta sede."
      error={errors.stepTwo?.barber_id?.message}
    >
      <Box
        sx={{
          flex: 1,
          minHeight: 0,
          overflowY: 'auto',
          pr: 0.5,
          display: 'grid',
          gridTemplateColumns: 'repeat(2, 1fr)',
          gap: 2,
          alignContent: 'start',
        }}
      >
        {barbers.map((barber) => {
          const selected = Number(selectedId) === Number(barber.id);
          return (
            <Paper
              key={barber.id}
              onClick={() => setValue('stepTwo.barber_id', Number(barber.id), { shouldValidate: true })}
              sx={{
                p: 1.5,
                cursor: 'pointer',
                position: 'relative',
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                justifyContent: 'center',
                borderRadius: 2,
                border: selected ? 2 : 1,
                borderColor: selected ? '#EAB308' : 'divider',
                bgcolor: selected ? 'rgba(250, 204, 21, 0.12)' : 'background.paper',
                boxShadow: selected ? 3 : 'none',
                transition: 'all 0.2s ease',
                '&:hover': {
                  borderColor: selected ? '#EAB308' : '#EAB308',
                  boxShadow: 3,
                  transform: 'translateY(-2px)',
                },
              }}
            >
              {selected && (
                <Iconify
                  icon="solar:check-circle-bold"
                  sx={{ position: 'absolute', top: 8, right: 8, color: '#EAB308', fontSize: 20 }}
                />
              )}
              <Avatar
                src={getAvatarSrc(barber)}
                sx={{
                  mb: 1,
                  width: 72,
                  height: 72,
                  bgcolor: selected ? '#111111' : 'grey.200',
                  color: selected ? '#FACC15' : 'grey.700',
                  fontWeight: 700,
                  fontSize: 24,
                  border: selected ? '3px solid' : '3px solid transparent',
                  borderColor: '#FACC15',
                }}
              >
                {getInitials(barber)}
              </Avatar>
              <Typography variant="body2" fontWeight={600} noWrap sx={{ display: 'block', maxWidth: '100%' }}>
                {barber.first_name} {barber.last_name}
              </Typography>
              <Typography variant="caption" color="text.secondary">
                Barbero
              </Typography>
            </Paper>
          );
        })}
      </Box>
    </StepLayout>
  );
}
