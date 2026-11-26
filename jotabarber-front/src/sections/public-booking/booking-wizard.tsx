import type { BookingFormValues } from 'src/hooks/use-public-booking';

import Box from '@mui/material/Box';
import Card from '@mui/material/Card';
import Button from '@mui/material/Button';
import LoadingButton from '@mui/lab/LoadingButton';

import { usePublicBooking } from 'src/hooks/use-public-booking';

import { Form } from 'src/components/hook-form';
import { Iconify } from 'src/components/iconify';

import { BranchStep } from './step-branch';
import { BarberStep } from './step-barber';
import { ConfirmStep } from './step-confirm';
import { ServicesStep } from './step-services';
import { ScheduleStep } from './step-schedule';
import { CompletedStep } from './step-completed';
import { BookingStepper } from './booking-stepper';

const STEP_FIELDS: (keyof BookingFormValues)[] = ['stepOne', 'stepTwo', 'stepThree', 'stepFour'];

export function BookingWizard() {
  const {
    methods,
    activeStep,
    completedStep,
    steps,
    branches,
    barbers,
    services,
    schedules,
    loadingBranches,
    loadingBarbers,
    loadingServices,
    loadingSchedules,
    isSubmitting,
    appointmentData,
    selectedDate,
    selectedTime,
    selectedServiceIds,
    selectedBranch,
    selectedBarber,
    handleNext,
    handleBack,
    handleReset,
    onSubmit,
  } = usePublicBooking();

  return (
    <Box
      display="flex"
      gap={3}
      flex={1}
      minHeight={0}
      alignItems="stretch"
      sx={{ width: 1, mx: 'auto', maxWidth: 1100 }}
    >
      <Card
        sx={{
          p: { xs: 2, sm: 4, md: 5 },
          flex: 1,
          minWidth: 0,
          minHeight: 0,
          display: 'flex',
          flexDirection: 'column',
          borderRadius: 3,
          bgcolor: '#161616',
          color: 'grey.200',
          boxShadow: (theme: any) => theme.customShadows?.z8 ?? 8,
          '& form': { display: 'flex', flexDirection: 'column', flex: 1, minHeight: 0 },
        }}
      >
        <Form methods={methods} onSubmit={onSubmit}>
          <BookingStepper steps={steps} activeStep={activeStep} />

          <Box
            gap={3}
            display="flex"
            flex={1}
            minHeight={0}
            flexDirection="column"
            sx={{
              p: { xs: 2, sm: 3 },
              mb: 3,
              minHeight: { xs: 220, sm: 300 },
              borderRadius: 2,
              bgcolor: 'background.paper',
              color: 'text.primary',
              boxShadow: 'inset 0 0 0 1px rgba(0,0,0,0.04)',
            }}
          >
            {activeStep === 0 && <BranchStep branches={branches} loading={loadingBranches} />}
            {activeStep === 1 && <BarberStep barbers={barbers} loading={loadingBarbers} />}
            {activeStep === 2 && <ServicesStep services={services} loading={loadingServices} />}
            {activeStep === 3 && (
              <ScheduleStep schedules={schedules} services={services} loading={loadingSchedules} />
            )}
            {activeStep === 4 && (
              <ConfirmStep
                branch={selectedBranch}
                barber={selectedBarber}
                date={selectedDate}
                time={selectedTime}
                services={services}
              />
            )}
            {completedStep && (
              <CompletedStep
                appointmentData={appointmentData}
                branch={selectedBranch}
                barber={selectedBarber}
                services={services}
                selectedServiceIds={selectedServiceIds}
                date={selectedDate}
                time={selectedTime}
                onReset={handleReset}
              />
            )}
          </Box>

          {!completedStep && (
            <Box display="flex" alignItems="center" sx={{ px: { xs: 0.5, sm: 1 } }}>
              {activeStep !== 0 && (
                <Button
                  onClick={handleBack}
                  startIcon={<Iconify icon="solar:arrow-left-linear" />}
                  sx={{ color: 'grey.300', '&:hover': { color: 'common.white' } }}
                >
                  Atrás
                </Button>
              )}

              <Box sx={{ flex: '1 1 auto' }} />

              {activeStep < 4 && (
                <Button
                  variant="contained"
                  size="large"
                  onClick={() => handleNext(STEP_FIELDS[activeStep])}
                  endIcon={<Iconify icon="solar:arrow-right-linear" />}
                  sx={{
                    px: 3,
                    borderRadius: 1.5,
                    bgcolor: '#FACC15',
                    color: '#111111',
                    '&:hover': { bgcolor: '#EAB308' },
                  }}
                >
                  Siguiente
                </Button>
              )}
              {activeStep === 4 && (
                <LoadingButton
                  type="submit"
                  variant="contained"
                  size="large"
                  loading={isSubmitting}
                  endIcon={<Iconify icon="solar:calendar-check-bold" />}
                  sx={{
                    px: 3,
                    borderRadius: 1.5,
                    bgcolor: '#FACC15',
                    color: '#111111',
                    '&:hover': { bgcolor: '#EAB308' },
                  }}
                >
                  Confirmar Reserva
                </LoadingButton>
              )}
            </Box>
          )}
        </Form>
      </Card>
    </Box>
  );
}
