import Card from '@mui/material/Card';
import Grid from '@mui/material/Grid';
import Stack from '@mui/material/Stack';
import Button from '@mui/material/Button';
import TextField from '@mui/material/TextField';
import Autocomplete from '@mui/material/Autocomplete';

import { Iconify } from 'src/components/iconify';

export function SalesFilters({ fromDate, toDate, branch, search, branches, onFromDate, onToDate, onBranch, onSearch, onClear }) {
  return (
    <Card sx={{ mb: 3 }}>
      <Stack spacing={2} sx={{ p: 3 }}>
        <Grid container spacing={2}>
          <Grid item xs={12} sm={3}>
            <TextField
              label="Desde"
              type="date"
              size="small"
              value={fromDate}
              onChange={(e) => onFromDate(e.target.value)}
              InputLabelProps={{ shrink: true }}
              fullWidth
            />
          </Grid>
          <Grid item xs={12} sm={3}>
            <TextField
              label="Hasta"
              type="date"
              size="small"
              value={toDate}
              onChange={(e) => onToDate(e.target.value)}
              InputLabelProps={{ shrink: true }}
              fullWidth
            />
          </Grid>
          <Grid item xs={12} sm={3}>
            <Autocomplete
              options={branches}
              getOptionLabel={(option) => option.name || ''}
              value={branch}
              onChange={(e, newValue) => onBranch(newValue)}
              renderInput={(params) => (
                <TextField {...params} label="Sucursal" size="small" />
              )}
              fullWidth
            />
          </Grid>
          <Grid item xs={12} sm={3}>
            <TextField
              label="Buscar"
              placeholder="N° venta, cliente, DNI o barbero"
              size="small"
              value={search}
              onChange={(e) => onSearch(e.target.value)}
              InputProps={{
                startAdornment: <Iconify icon="eva:search-fill" sx={{ color: 'text.disabled', mr: 1 }} />,
              }}
              fullWidth
            />
          </Grid>
        </Grid>
        <Button variant="outlined" onClick={onClear} sx={{ alignSelf: 'flex-start' }}>
          Limpiar Filtros
        </Button>
      </Stack>
    </Card>
  );
}
