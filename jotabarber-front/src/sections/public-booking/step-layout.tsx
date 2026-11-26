import type { ReactNode } from 'react';

import Box from '@mui/material/Box';
import Grid from '@mui/material/Grid';
import Skeleton from '@mui/material/Skeleton';
import Typography from '@mui/material/Typography';

import { Iconify } from 'src/components/iconify';

export function StepLoadingSkeleton() {
  return (
    <Grid container spacing={2}>
      {[0, 1, 2, 3].map((index) => (
        <Grid item xs={12} sm={6} key={index}>
          <Skeleton variant="rounded" height={96} />
        </Grid>
      ))}
    </Grid>
  );
}

interface StepLayoutProps {
  title: ReactNode;
  step?: number;
  totalSteps?: number;
  icon?: string;
  loading?: boolean;
  empty?: boolean;
  emptyMessage?: ReactNode;
  error?: ReactNode;
  children?: ReactNode;
}

export function StepLayout({
  title,
  step,
  totalSteps = 5,
  icon,
  loading = false,
  empty = false,
  emptyMessage,
  error,
  children,
}: StepLayoutProps) {
  return (
    <Box sx={{ display: 'flex', flexDirection: 'column', flex: 1, minHeight: 0 }}>
      {step && (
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
          Paso {step} de {totalSteps}
        </Typography>
      )}
      <Box display="flex" alignItems="center" sx={{ mb: 2.5 }}>
        {icon && (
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
            <Iconify icon={icon} width={22} />
          </Box>
        )}
        <Typography variant="h6" sx={{ fontWeight: 700, letterSpacing: -0.3 }}>
          {title}
        </Typography>
      </Box>

      {loading ? (
        <StepLoadingSkeleton />
      ) : empty ? (
        <Box
          display="flex"
          flexDirection="column"
          alignItems="center"
          justifyContent="center"
          sx={{ py: 6, borderRadius: 1.5, border: (theme: any) => `dashed 1px ${theme.vars.palette.divider}` }}
        >
          <Iconify icon="solar:inbox-linear" width={48} sx={{ color: 'text.disabled', mb: 1.5 }} />
          <Typography variant="body2" color="text.secondary" textAlign="center">
            {emptyMessage}
          </Typography>
        </Box>
      ) : (
        children
      )}

      {error && (
        <Typography variant="caption" color="error" sx={{ mt: 1.5, display: 'block' }}>
          {error}
        </Typography>
      )}
    </Box>
  );
}
