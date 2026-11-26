import type { PublicBarber, PublicBranch, PublicService, BookingFormValues } from 'src/hooks/use-public-booking';

import { useFormContext } from 'react-hook-form';
import { useRef, useState, useEffect } from 'react';
import dayjs from 'dayjs';
import 'dayjs/locale/es';

import Box from '@mui/material/Box';
import Card from '@mui/material/Card';
import Typography from '@mui/material/Typography';
import CardContent from '@mui/material/CardContent';
import CircularProgress from '@mui/material/CircularProgress';

import { publicBookingApi } from 'src/api/public-booking';

import { toast } from 'src/components/snackbar';
import { Field } from 'src/components/hook-form';
import { Iconify } from 'src/components/iconify';

interface ConfirmStepProps {
  branch?: PublicBranch;
  barber?: PublicBarber;
  date: string;
  time: string;
  services?: PublicService[];
}

export function ConfirmStep({ branch, barber, date, time, services = [] }: ConfirmStepProps) {
  const { watch, setValue, formState: { errors } } = useFormContext<BookingFormValues>();
  const dni = watch('stepFive.customer_dni');
  const customerError = errors.stepFive?.customer_name?.message
    || errors.stepFive?.customer_phone?.message
    || errors.stepFive?.customer_email?.message
    || errors.stepFive?.customer_dni?.message;
  const selectedIds = watch('stepThree.service_ids') || [];
  const [searchingDni, setSearchingDni] = useState(false);
  const [nameLocked, setNameLocked] = useState(false);
  const lastSearchedDni = useRef('');

  useEffect(() => {
    const cleanDni = (dni || '').replace(/\D/g, '');
    if (cleanDni.length !== 8) {
      setNameLocked(false);
      return;
    }
    if (cleanDni === lastSearchedDni.current) return;

    lastSearchedDni.current = cleanDni;
    const search = async () => {
      setSearchingDni(true);
      try {
        const response = await publicBookingApi.getDni(cleanDni);
        const person = response.data;
        if (person?.full_name) {
          setValue('stepFive.customer_name', person.full_name, { shouldValidate: true });
          setNameLocked(true);
          toast.success(`Cliente encontrado: ${person.full_name}`);
        }
      } catch (error) {
        lastSearchedDni.current = '';
        setNameLocked(false);
        const message = (error as { response?: { data?: { message?: string } } })?.response?.data?.message
          || 'No se pudo consultar el DNI';
        toast.error(message);
      } finally {
        setSearchingDni(false);
      }
    };
    search();
  }, [dni, setValue]);

  const selectedServices = services.filter((service) =>
    selectedIds.includes(Number(service.id))
  );
  const formattedDate = date ? dayjs(date).locale('es').format('ddd DD/MM/YYYY') : date;

  return (
    <Box>
      <Box>
        <Typography
          variant="caption"
          sx={{
            display: 'block',
            mb: 0.5,
            fontWeight: 700,
            letterSpacing: 1,
            color: '#CA8A04',
            textTransform: 'uppercase',
          }}
        >
          Paso 5 de 5
        </Typography>
      </Box>
      <Box display="flex" alignItems="center" sx={{ mb: 2 }}>
        <Iconify icon="solar:clipboard-check-bold-duotone" width={22} sx={{ mr: 1, color: 'text.secondary' }} />
        <Typography variant="subtitle1" sx={{ fontWeight: 600 }}>
          Confirma tu reserva
        </Typography>
      </Box>

      <Card sx={{ mb: 3, borderRadius: 2 }}>
        <CardContent>
          {[
            { icon: 'solar:buildings-2-bold-duotone', label: 'Sede', value: branch?.name },
            { icon: 'solar:user-bold-duotone', label: 'Barbero', value: barber ? `${barber.first_name} ${barber.last_name}` : null },
            { icon: 'solar:calendar-mark-bold-duotone', label: 'Fecha', value: formattedDate },
            { icon: 'solar:clock-circle-bold-duotone', label: 'Horario', value: time },
          ].map((row) => (
            <Box key={row.label} display="flex" alignItems="flex-start" sx={{ mb: 1.5 }}>
              <Box
                sx={{
                  width: 32,
                  height: 32,
                  mr: 1.5,
                  borderRadius: 1,
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  flexShrink: 0,
                  color: '#CA8A04',
                  bgcolor: 'rgba(250, 204, 21, 0.15)',
                }}
              >
                <Iconify icon={row.icon} width={18} />
              </Box>
              <Box sx={{ minWidth: 0 }}>
                <Typography variant="caption" color="text.secondary" display="block" sx={{ lineHeight: 1.2 }}>
                  {row.label}
                </Typography>
                <Typography variant="body2" sx={{ fontWeight: 600 }}>
                  {row.value}
                </Typography>
              </Box>
            </Box>
          ))}

          <Box sx={{ mt: 2, pt: 2, borderTop: (theme: any) => `dashed 1px ${theme.vars.palette.divider}` }}>
            <Box display="flex" alignItems="center" sx={{ mb: 1 }}>
              <Iconify icon="solar:scissors-bold-duotone" width={18} sx={{ mr: 1, color: '#CA8A04' }} />
              <Typography variant="subtitle2" sx={{ fontWeight: 700 }}>
                Servicios
              </Typography>
            </Box>
            {selectedServices.map((service) => (
              <Typography key={service.id} variant="body2" color="text.secondary" sx={{ pl: 3.5 }}>
                • {service.name}
              </Typography>
            ))}
            <Typography variant="body2" color="text.secondary" sx={{ pl: 3.5, mt: 0.5 }}>
              <strong>Duración aproximada:</strong> 60 min
            </Typography>
          </Box>
        </CardContent>
      </Card>

      <Box display="flex" alignItems="center" sx={{ mt: 3, mb: 2.5 }}>
        <Box
          sx={{
            width: 42,
            height: 42,
            mr: 1.5,
            borderRadius: 1.5,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            flexShrink: 0,
            color: '#CA8A04',
            bgcolor: 'rgba(250, 204, 21, 0.15)',
          }}
        >
          <Iconify icon="solar:user-id-bold-duotone" width={22} />
        </Box>
        <Typography variant="h6" sx={{ fontWeight: 700, letterSpacing: -0.3 }}>
          Tus datos
        </Typography>
      </Box>

      {customerError && (
        <Typography variant="caption" color="error" sx={{ mb: 1.5, display: 'block' }}>
          {customerError}
        </Typography>
      )}

      {searchingDni && (
        <Box display="flex" alignItems="center" sx={{ mb: 2 }}>
          <CircularProgress size={16} sx={{ mr: 1 }} />
          <Typography variant="body2" color="text.secondary">
            Cargando datos, espera un momento...
          </Typography>
        </Box>
      )}

      <Field.Text
        name="stepFive.customer_dni"
        label={searchingDni ? 'Consultando DNI...' : 'DNI (opcional)'}
        fullWidth
        disabled={searchingDni}
        sx={{ mb: 2 }}
      />

      <Field.Text
        name="stepFive.customer_name"
        label="Nombre Completo"
        fullWidth
        disabled={nameLocked}
        sx={{ mb: 2 }}
      />

      <Field.Text
        name="stepFive.customer_phone"
        label="Teléfono"
        fullWidth
        sx={{ mb: 2 }}
      />

      <Field.Text
        name="stepFive.customer_email"
        label="Correo Electrónico (opcional)"
        fullWidth
        sx={{ mb: 2 }}
      />

      <Field.Text
        name="stepFive.notes"
        label="Notas adicionales (opcional)"
        multiline
        rows={3}
        fullWidth
      />
    </Box>
  );
}
