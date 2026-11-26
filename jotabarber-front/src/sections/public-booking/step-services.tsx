import { useMemo } from 'react';
import type { PublicService, BookingFormValues } from 'src/hooks/use-public-booking';

import { useFormContext } from 'react-hook-form';

import Box from '@mui/material/Box';
import Grid from '@mui/material/Grid';
import Stack from '@mui/material/Stack';
import Avatar from '@mui/material/Avatar';
import Typography from '@mui/material/Typography';

import { Iconify } from 'src/components/iconify';

import { StepLayout } from './step-layout';
import { SelectableCard } from './selectable-card';

interface ServicesStepProps {
  services: PublicService[];
  loading: boolean;
}

export function ServicesStep({ services, loading }: ServicesStepProps) {
  const { watch, setValue, formState: { errors } } = useFormContext<BookingFormValues>();
  const selectedIds = watch('stepThree.service_ids') || [];

  // Agrupa variantes del mismo servicio ("Ondulación 1", "Ondulación 2" -> "Ondulación")
  const groups = useMemo(() => {
    const map = new Map<string, PublicService[]>();
    services.forEach((service) => {
      const base = service.name.replace(/\s*-?\s*\d+$/, '').trim() || service.name;
      if (!map.has(base)) map.set(base, []);
      map.get(base)!.push(service);
    });
    return [...map.entries()].map(([name, items]) => ({
      name,
      items: [...items].sort((a, b) => Number(a.id) - Number(b.id)),
    }));
  }, [services]);

  const toggleGroup = (items: PublicService[]) => {
    const ids = items.map((s) => Number(s.id));
    const anySelected = ids.some((id) => selectedIds.includes(id));
    const next = anySelected
      ? selectedIds.filter((value) => !ids.includes(value))
      : [...selectedIds, ids[0]];
    setValue('stepThree.service_ids', next, { shouldValidate: true });
  };

  const selectedServices = services.filter((service) =>
    selectedIds.includes(Number(service.id))
  );

  return (
    <StepLayout
      step={3}
      title="Selecciona los servicios que deseas"
      icon="solar:scissors-bold-duotone"
      loading={loading}
      empty={!loading && services.length === 0}
      emptyMessage="No hay servicios disponibles en esta sede."
      error={errors.stepThree?.service_ids?.message}
    >
      <Box sx={{ flex: 1, minHeight: 0, overflowY: 'auto', pr: 0.5 }}>
      <Grid container spacing={1.5}>
        {groups.map((group) => {
          const ids = group.items.map((s) => Number(s.id));
          const selected = ids.some((id) => selectedIds.includes(id));
          return (
            <Grid item xs={12} sm={6} key={group.name}>
              <SelectableCard
                selected={selected}
                onClick={() => toggleGroup(group.items)}
              >
                <Avatar
                  sx={{
                    width: 48,
                    height: 48,
                    bgcolor: selected ? '#111111' : 'background.neutral',
                    color: selected ? '#FACC15' : 'text.secondary',
                    flexShrink: 0,
                  }}
                >
                  <Iconify icon="solar:scissors-bold" width={24} />
                </Avatar>
                <Box sx={{ flex: 1, minWidth: 0 }}>
                  <Typography variant="subtitle2" noWrap>
                    {group.name}
                  </Typography>
                  <Typography variant="body2" color="text.secondary" noWrap>
                    {group.items[0].duration_minutes} min{group.items.length > 1 ? ` · ${group.items.length} opciones` : ''}
                  </Typography>
                </Box>
                {selected && (
                  <Iconify icon="solar:check-circle-bold" width={24} sx={{ color: '#EAB308', flexShrink: 0 }} />
                )}
              </SelectableCard>
            </Grid>
          );
        })}
      </Grid>
      </Box>

      {selectedServices.length > 0 && (
        <Stack
          direction="row"
          alignItems="center"
          justifyContent="space-between"
          sx={{
            mt: 2,
            pt: 2,
            px: 1,
            borderTop: (theme: any) => `dashed 1px ${theme.vars.palette.divider}`,
          }}
        >
          <Typography variant="body2" color="text.secondary">
            {selectedServices.length} {selectedServices.length === 1 ? 'servicio' : 'servicios'}
          </Typography>
        </Stack>
      )}
    </StepLayout>
  );
}
