import Box from '@mui/material/Box';
import Step from '@mui/material/Step';
import MuiStepper from '@mui/material/Stepper';
import StepLabel from '@mui/material/StepLabel';

import { Iconify } from 'src/components/iconify';

interface BookingStepperProps {
  steps: string[];
  activeStep: number;
}

export function BookingStepper({ steps, activeStep }: BookingStepperProps) {
  return (
    <MuiStepper
      activeStep={activeStep}
      alternativeLabel
      sx={{
        mb: 4,
        '& .MuiStepLabel-label': { color: 'grey.400' },
        '& .Mui-active .MuiStepLabel-label, & .Mui-completed .MuiStepLabel-label': { color: 'common.white' },
        '& .MuiStepConnector-line': { borderColor: 'grey.700' },
      }}
    >
      {steps.map((label, index) => (
        <Step key={label}>
          <StepLabel
            sx={{
              '& .MuiStepLabel-label': { display: { xs: 'none', sm: 'block' } },
            }}
            StepIconComponent={({ active, completed }) => (
              <Box
                display="flex"
                alignItems="center"
                justifyContent="center"
                sx={{
                  width: 24,
                  height: 24,
                  borderRadius: '50%',
                  color: 'text.disabled',
                  typography: 'subtitle2',
                  bgcolor: 'action.disabledBackground',
                  ...(active && { bgcolor: '#FACC15', color: '#111111' }),
                  ...(completed && { bgcolor: '#FACC15', color: '#111111' }),
                }}
              >
                {completed ? (
                  <Iconify width={14} icon="mingcute:check-fill" />
                ) : (
                  <Box sx={{ typography: 'subtitle2' }}>{index + 1}</Box>
                )}
              </Box>
            )}
          >
            {label}
          </StepLabel>
        </Step>
      ))}
    </MuiStepper>
  );
}
