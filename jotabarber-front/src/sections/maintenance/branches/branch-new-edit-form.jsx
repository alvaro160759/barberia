import { useState } from 'react';

import Box from '@mui/material/Box';
import Card from '@mui/material/Card';
import Stack from '@mui/material/Stack';
import Button from '@mui/material/Button';
import Switch from '@mui/material/Switch';
import Grid from '@mui/material/Unstable_Grid2';
import TextField from '@mui/material/TextField';
import Typography from '@mui/material/Typography';
import FormControlLabel from '@mui/material/FormControlLabel';

import { useBranches } from 'src/hooks/use-branches';

import { CONFIG } from 'src/config-global';

import { UploadAvatar } from 'src/components/upload';

export function BranchNewEditForm({ currentBranch, onSuccess }) {
  const { createBranch, updateBranch, loading } = useBranches();

  const [formData, setFormData] = useState({
    code: currentBranch?.code || '',
    name: currentBranch?.name || '',
    address: currentBranch?.address || '',
    phone: currentBranch?.phone || '',
    active: currentBranch?.active ?? true,
  });
  const [image, setImage] = useState(() => {
    if (!currentBranch?.image) return null;
    const base = `${CONFIG.site.serverUrl}${currentBranch.image}`;
    return currentBranch.updated_at ? `${base}?v=${encodeURIComponent(currentBranch.updated_at)}` : base;
  });

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      let payload = formData;
      if (image instanceof File) {
        payload = new FormData();
        Object.entries({ ...formData, active: formData.active ? 1 : 0 }).forEach(([key, value]) => {
          if (value !== '' && value !== null && value !== undefined) payload.append(key, value);
        });
        payload.append('image', image);
        if (currentBranch) payload.append('_method', 'PUT');
      }
      if (currentBranch) {
        await updateBranch(currentBranch.id, payload);
      } else {
        await createBranch(payload);
      }
      onSuccess();
    } catch (error) {
      console.error('Error saving branch:', error);
      // El error ya es manejado por el hook con toast
    }
  };

  return (
    <form onSubmit={handleSubmit}>
      <Grid container spacing={3}>
        <Grid xs={12} md={3}>
          <Card sx={{ p: 3, height: '100%', display: 'flex', flexDirection: 'column' }}>
            <Stack spacing={2} sx={{ flexGrow: 1 }}>
              <Box sx={{ textAlign: 'center' }}>
                <Typography variant="subtitle1" fontWeight={600}>
                  Imagen de la sede
                </Typography>
                <Typography variant="caption" color="text.secondary">
                  Se muestra en el paso de selección de la reserva
                </Typography>
              </Box>
              <Box sx={{ display: 'flex', justifyContent: 'center', flexGrow: 1, alignItems: 'center' }}>
                <UploadAvatar
                  sx={{ width: 200, height: 200 }}
                  value={image}
                  onDrop={(accepted) => setImage(accepted[0])}
                  visibleByDefault
                />
              </Box>
              <Typography variant="caption" color="text.secondary" sx={{ textAlign: 'center' }}>
                JPG, PNG o WebP · máx. 4MB
              </Typography>
            </Stack>
          </Card>
        </Grid>
        <Grid xs={12} md={9} sx={{ display: 'flex' }}>
          <Card sx={{ p: 3, flexGrow: 1, display: 'flex', flexDirection: 'column' }}>
            <Grid container spacing={3}>
              <Grid xs={12} md={6}>
                <TextField
                  fullWidth
                  label="Código"
                  value={formData.code}
                  disabled
                  inputProps={{ maxLength: 20 }}
                />
              </Grid>
              <Grid xs={12} md={6}>
                <TextField
                  fullWidth
                  label="Nombre"
                  value={formData.name}
                  onChange={(e) => setFormData({ ...formData, name: e.target.value.toUpperCase() })}
                  inputProps={{ maxLength: 120 }}
                  required
                />
              </Grid>
              <Grid xs={12}>
                <TextField
                  fullWidth
                  label="Dirección"
                  value={formData.address}
                  onChange={(e) => setFormData({ ...formData, address: e.target.value.toUpperCase() })}
                  inputProps={{ maxLength: 255 }}
                />
              </Grid>
              <Grid xs={12} md={6}>
                <TextField
                  fullWidth
                  label="Teléfono"
                  value={formData.phone}
                  onChange={(e) => setFormData({ ...formData, phone: e.target.value.toUpperCase() })}
                  inputProps={{ maxLength: 30 }}
                />
              </Grid>
              <Grid xs={12} md={6}>
                <FormControlLabel
                  control={
                    <Switch
                      checked={formData.active}
                      onChange={(e) => setFormData({ ...formData, active: e.target.checked })}
                    />
                  }
                  label="Activo"
                />
              </Grid>
              <Grid xs={12}>
                <Stack direction="row" spacing={2} justifyContent="flex-end">
                  <Button
                    type="button"
                    variant="outlined"
                    onClick={onSuccess}
                    disabled={loading}
                  >
                    Cancelar
                  </Button>
                  <Button type="submit" variant="contained" disabled={loading}>
                    {loading ? 'Guardando...' : currentBranch ? 'Actualizar' : 'Crear'}
                  </Button>
                </Stack>
              </Grid>
            </Grid>
          </Card>
        </Grid>
      </Grid>
    </form>
  );
}
