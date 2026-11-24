import type { PublicBranch, BookingFormValues } from 'src/hooks/use-public-booking';

import { useFormContext } from 'react-hook-form';

import Box from '@mui/material/Box';
import Chip from '@mui/material/Chip';
import Grid from '@mui/material/Grid';
import Typography from '@mui/material/Typography';

import { CONFIG } from 'src/config-global';
import { varAlpha } from 'src/theme/styles';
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
      title="Selecciona la sede"
      icon="solar:buildings-2-bold-duotone"
      loading={loading}
      empty={!loading && branches.length === 0}
      emptyMessage="No hay sedes disponibles en este momento. Inténtalo más tarde."
      error={errors.stepOne?.branch_id?.message}
    >
      <Grid container spacing={2.5}>
        {branches.map((branch) => {
          const selected = Number(selectedId) === Number(branch.id);
          const imageSrc = getImageSrc(branch);
          return (
            <Grid item xs={12} key={branch.id}>
              <SelectableCard
                selected={selected}
                onClick={() => setValue('stepOne.branch_id', Number(branch.id), { shouldValidate: true })}
                contentSx={{
                  display: 'flex',
                  alignItems: 'stretch',
                  gap: 0,
                  p: 0,
                  overflow: 'hidden',
                  minHeight: 170,
                }}
              >
                <Box
                  sx={{
                    width: { xs: 120, sm: 200 },
                    height: { xs: 120, sm: 160 },
                    flexShrink: 0,
                    alignSelf: 'center',
                    mx: { xs: 1, sm: 1.5 },
                    my: 1.5,
                    position: 'relative',
                    overflow: 'hidden',
                    borderRadius: 2,
                    bgcolor: (theme: any) => varAlpha(theme.vars.palette.primary.mainChannel, 0.08),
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
                        sx={{ fontSize: 72, color: 'primary.main', opacity: 0.4 }}
                      />
                    </Box>
                  )}
                  {selected && (
                    <Box
                      sx={{
                        position: 'absolute',
                        top: 8,
                        left: 8,
                        width: 26,
                        height: 26,
                        borderRadius: '50%',
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'center',
                        bgcolor: 'primary.main',
                        color: 'primary.contrastText',
                        boxShadow: 2,
                      }}
                    >
                      <Iconify icon="solar:check-bold" width={16} />
                    </Box>
                  )}
                </Box>

                <Box sx={{ flex: 1, minWidth: 0, p: 2.5, display: 'flex', flexDirection: 'column' }}>
                  <Box sx={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', gap: 1 }}>
                    <Typography variant="h6" sx={{ fontWeight: 700, lineHeight: 1.3 }}>
                      {branch.name}
                    </Typography>
                    {selected && (
                      <Chip
                        size="small"
                        color="primary"
                        label="Seleccionada"
                        icon={<Iconify icon="solar:check-circle-bold" width={16} />}
                        sx={{ flexShrink: 0 }}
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

                  <Box sx={{ flexGrow: 1 }} />

                  <Typography
                    variant="caption"
                    sx={{
                      mt: 2,
                      display: 'inline-flex',
                      alignItems: 'center',
                      gap: 0.5,
                      color: selected ? 'primary.main' : 'text.disabled',
                      fontWeight: 600,
                    }}
                  >
                    <Iconify icon={selected ? 'solar:check-circle-bold' : 'solar:cursor-bold'} width={14} />
                    {selected ? 'Sede elegida' : 'Toca para seleccionar'}
                  </Typography>
                </Box>
              </SelectableCard>
            </Grid>
          );
        })}
      </Grid>
    </StepLayout>
  );
}
