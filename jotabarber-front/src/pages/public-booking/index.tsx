import { Helmet } from 'react-helmet-async';

import Box from '@mui/material/Box';
import Typography from '@mui/material/Typography';

import { CONFIG } from 'src/config-global';
import { Iconify } from 'src/components/iconify';

import { BookingWizard } from 'src/sections/public-booking';

const metadata = { title: `Reserva Pública | ${CONFIG.site.name}` };

export default function PublicBookingPage() {
  return (
    <>
      <Helmet>
        <title>{metadata.title}</title>
      </Helmet>

      <Box
        component="main"
        sx={{
          minHeight: '100vh',
          display: 'flex',
          flexDirection: 'column',
          bgcolor: '#0B0B0B',
          py: { xs: 3, md: 6 },
          px: { xs: 2, sm: 3 },
        }}
      >
        <Box sx={{ width: 1, maxWidth: 1100, mx: 'auto', mb: { xs: 3, md: 4 }, textAlign: 'center' }}>
          <Box
            sx={{
              width: 64,
              height: 64,
              mx: 'auto',
              mb: 1.5,
              borderRadius: '50%',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              color: '#111111',
              bgcolor: '#FACC15',
              boxShadow: '0 8px 24px rgba(250, 204, 21, 0.35)',
            }}
          >
            <Iconify icon="solar:scissors-bold-duotone" width={32} />
          </Box>
          <Typography variant="h4" sx={{ fontWeight: 800, letterSpacing: -0.5, color: 'common.white' }}>
            {CONFIG.site.name}
          </Typography>
          <Typography variant="body1" sx={{ mt: 0.5, color: 'grey.400' }}>
            Reserva tu cita en línea en menos de un minuto
          </Typography>
        </Box>

        <BookingWizard />
      </Box>
    </>
  );
}
