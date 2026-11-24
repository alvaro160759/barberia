import Stack from '@mui/material/Stack';
import MenuItem from '@mui/material/MenuItem';
import TextField from '@mui/material/TextField';
import Autocomplete from '@mui/material/Autocomplete';

import { paths } from 'src/routes/paths';

import { useSchedules } from 'src/hooks/use-schedules';

import { DashboardContent } from 'src/layouts/dashboard';

import { CustomBreadcrumbs } from 'src/components/custom-breadcrumbs';

import { TimeOffCard } from './time-off-card';
import { WeeklyScheduleCard } from './weekly-schedule-card';

const barberLabel = (barber) => `${barber.first_name ?? ''} ${barber.last_name ?? ''}`.trim();

export function ScheduleManagementView() {
  const {
    branches,
    selectedBranch,
    handleBranchChange,
    barbers,
    selectedBarberId,
    setSelectedBarberId,
    schedulesByWeekday,
    timeOff,
    loadingBarbers,
    loadingSchedules,
    loadingTimeOff,
    replaceSchedule,
    clearSchedule,
    createTimeOff,
    deleteTimeOff,
    barberName,
  } = useSchedules();

  return (
    <DashboardContent>
      <CustomBreadcrumbs
        heading="Horarios y Disponibilidad"
        links={[
          { name: 'Dashboard', href: paths.dashboard.root },
          { name: 'Horarios' },
        ]}
        sx={{ mb: { xs: 3, md: 5 } }}
      />

      <Stack
        direction="row"
        spacing={2}
        useFlexGap
        sx={{ mb: 2, flexWrap: 'wrap' }}
      >
        <TextField
          select
          size="small"
          label="Sede"
          value={selectedBranch}
          onChange={handleBranchChange}
          sx={{ minWidth: 220 }}
        >
          {branches.map((branch) => (
            <MenuItem key={branch.id} value={String(branch.id)}>
              {branch.name}
            </MenuItem>
          ))}
        </TextField>

        <Autocomplete
          size="small"
          sx={{ minWidth: 240, flexGrow: { sm: 1 }, maxWidth: { sm: 360 } }}
          options={barbers}
          value={barbers.find((b) => String(b.id) === String(selectedBarberId)) || null}
          onChange={(event, value) => setSelectedBarberId(value ? String(value.id) : '')}
          getOptionLabel={barberLabel}
          isOptionEqualToValue={(option, value) => option.id === value?.id}
          renderInput={(params) => <TextField {...params} label="Barbero" />}
        />
      </Stack>

      <Stack spacing={3}>
        <WeeklyScheduleCard
          selectedBarberId={selectedBarberId}
          schedulesByWeekday={schedulesByWeekday}
          loading={loadingBarbers || loadingSchedules}
          onReplace={replaceSchedule}
          onClear={clearSchedule}
        />

        <TimeOffCard
          barbers={barbers}
          timeOff={timeOff}
          loading={loadingBarbers || loadingTimeOff}
          onCreate={createTimeOff}
          onDelete={deleteTimeOff}
          barberName={barberName}
        />
      </Stack>
    </DashboardContent>
  );
}
