import type { PublicBranch, BookingFormValues } from 'src/hooks/use-public-booking';

import { useFormContext } from 'react-hook-form';

import Box from '@mui/material/Box';
import Chip from '@mui/material/Chip';
import Grid from '@mui/material/Grid';
import Typography from '@mui/material/Typography';

import { CONFIG } from 'src/config-global';
import { Iconify } from 'src/components/iconify';

import { StepLayout } from './step-layout';
import { SelectableCard } from './selectable-card';

interface BranchStepProps {
  branches: PublicBranch[];
  loading: boolean;
}

export function BranchStep({ branches, loading }: BranchStepProps) {
  const { watch, setValue, formState: { errors } } = useFormContext<BookingFormValues>();
  const selectedId = watch('stepOne.branch_id');

  const getImageSrc = (branch: PublicBranch) => {
    if (!branch.image) return undefined;
    const base = branch.image.startsWith('http') ? branch.image : `${CONFIG.site.serverUrl}${branch.image}`;
    // El archivo siempre tiene el mismo nombre: cache-bust con updated_at
    return branch.updated_at ? `${base}?v=${encodeURIComponent(branch.updated_at)}` : base;
  };

  return (
    <StepLayout
      step={1}
      title="Selecciona la sede"
      icon="solar:buildings-2-bold-duotone"
      loading={loading}
      empty={!loading && branches.length === 0}
      emptyMessage="No hay sedes disponibles en este momento. Inténtalo más tarde."
      error={errors.stepOne?.branch_id?.message}
    >
      <Grid container spacing={2}>
        {branches.map((branch) => {
          const selected = Number(selectedId) === Number(branch.id);
          const imageSrc = getImageSrc(branch);
          return (
            <Grid item xs={12} sm={6} key={branch.id}>
              <SelectableCard
                selected={selected}
                onClick={() => setValue('stepOne.branch_id', Number(branch.id), { shouldValidate: true })}
                contentSx={{
                  display: 'flex',
                  alignItems: 'stretch',
                  gap: 0,
                  p: 0,
                  overflow: 'hidden',
                  minHeight: 120,
                }}
              >
                <Box
                  sx={{
                    width: { xs: 90, sm: 130 },
                    height: { xs: 90, sm: 120 },
                    flexShrink: 0,
                    alignSelf: 'center',
                    mx: { xs: 1, sm: 1.5 },
                    my: 1.5,
                    position: 'relative',
                    overflow: 'hidden',
                    borderRadius: 2,
                    bgcolor: 'rgba(250, 204, 21, 0.12)',
                  }}
                >
                  {imageSrc ? (
                    <Box
                      component="img"
                      src={imageSrc}
                      alt={branch.name}
                      sx={{
                        width: 1,
                        height: 1,
                        objectFit: 'cover',
                        display: 'block',
                        transition: 'transform 0.3s',
                        '.MuiCard-root:hover &': { transform: 'scale(1.05)' },
                      }}
                    />
                  ) : (
                    <Box
                      sx={{
                        width: 1,
                        height: 1,
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'center',
                      }}
                    >
                      <Iconify
                        icon="solar:shop-2-bold-duotone"
                        sx={{ fontSize: 72, color: '#EAB308', opacity: 0.5 }}
                      />
                    </Box>
                  )}
                </Box>

                <Box sx={{ flex: 1, minWidth: 0, p: 1.5, display: 'flex', flexDirection: 'column' }}>
                  <Box sx={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', gap: 1 }}>
                    <Typography variant="subtitle1" sx={{ fontWeight: 700, lineHeight: 1.3 }}>
                      {branch.name}
                    </Typography>
                    {selected && (
                      <Chip
                        size="small"
                        label="Seleccionada"
                        icon={<Iconify icon="solar:check-circle-bold" width={16} />}
                        sx={{ flexShrink: 0, bgcolor: '#FACC15', color: '#111111', fontWeight: 700 }}
                      />
                    )}
                  </Box>

                  {branch.address && (
                    <Box sx={{ display: 'flex', alignItems: 'flex-start', gap: 0.75, mt: 1.5 }}>
                      <Iconify
                        icon="solar:map-point-bold"
                        sx={{ fontSize: 18, color: 'text.secondary', mt: '2px', flexShrink: 0 }}
                      />
                      <Typography variant="body2" color="text.secondary" sx={{ lineHeight: 1.5 }}>
                        {branch.address}
                      </Typography>
                    </Box>
                  )}

                  {branch.phone && (
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.75, mt: 1 }}>
                      <Iconify
                        icon="solar:phone-bold"
                        sx={{ fontSize: 18, color: 'text.secondary', flexShrink: 0 }}
                      />
                      <Typography variant="body2" color="text.secondary">
                        {branch.phone}
                      </Typography>
                    </Box>
                  )}

                </Box>
              </SelectableCard>
            </Grid>
          );
        })}
      </Grid>
    </StepLayout>
  );
}
