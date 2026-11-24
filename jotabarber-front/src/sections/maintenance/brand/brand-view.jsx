import { useRef, useState } from 'react';

import Box from '@mui/material/Box';
import Card from '@mui/material/Card';
import Button from '@mui/material/Button';
import Grid from '@mui/material/Unstable_Grid2';
import Typography from '@mui/material/Typography';
import CardHeader from '@mui/material/CardHeader';
import LoadingButton from '@mui/lab/LoadingButton';
import CardContent from '@mui/material/CardContent';
import CardActions from '@mui/material/CardActions';

import { paths } from 'src/routes/paths';

import { useBrandImages } from 'src/hooks/use-brand-images';

import axios from 'src/utils/axios';

import { DashboardContent } from 'src/layouts/dashboard';
import { brandApi, refreshBrandImages } from 'src/api/brand';

import { toast } from 'src/components/snackbar';
import { Iconify } from 'src/components/iconify';
import { CustomBreadcrumbs } from 'src/components/custom-breadcrumbs';

// ----------------------------------------------------------------------

const IMAGE_ITEMS = [
  {
    type: 'logo_full',
    title: 'Logo extendido',
    description: 'Se muestra en el menú lateral y en el login.',
    recommended: 'Horizontal · recomendado 600×200 px (proporción 3:1) · PNG/WebP con fondo transparente',
    previewHeight: 90,
    objectFit: 'contain',
  },
  {
    type: 'logo_mini',
    title: 'Logo corto',
    description: 'Se muestra cuando el menú está en modo mini y en el splash de carga.',
    recommended: 'Cuadrado · recomendado 512×512 px · PNG/WebP con fondo transparente',
    previewHeight: 90,
    objectFit: 'contain',
  },
  {
    type: 'login_bg',
    title: 'Imagen del login',
    description: 'Imagen lateral de la pantalla de inicio de sesión.',
    recommended: 'Vertical · recomendado 1200×1600 px (proporción 3:4) · JPG/PNG/WebP',
    previewHeight: 220,
    objectFit: 'cover',
  },
];

function BrandImageCard({ item, image, isCustom }) {
  const inputRef = useRef(null);
  const [file, setFile] = useState(null);
  const [uploading, setUploading] = useState(false);
  const [resetting, setResetting] = useState(false);
  const [preview, setPreview] = useState(null);

  const handleSelect = (event) => {
    const selected = event.target.files?.[0] || null;
    if (preview) URL.revokeObjectURL(preview);
    setFile(selected);
    setPreview(selected ? URL.createObjectURL(selected) : null);
  };

  const handleUpload = async () => {
    if (!file) return;
    setUploading(true);
    try {
      const formData = new FormData();
      formData.append('type', item.type);
      formData.append('image', file);
      await axios.post(brandApi.upload, formData);
      toast.success(`${item.title} actualizado.`);
      setFile(null);
      if (preview) URL.revokeObjectURL(preview);
      setPreview(null);
      if (inputRef.current) inputRef.current.value = '';
      await refreshBrandImages();
    } catch (error) {
      toast.error(error?.message || 'Error al subir la imagen');
    } finally {
      setUploading(false);
    }
  };

  const handleReset = async () => {
    setResetting(true);
    try {
      await axios.delete(brandApi.reset(item.type));
      toast.success(`${item.title} restaurada a la predeterminada.`);
      await refreshBrandImages();
    } catch (error) {
      toast.error(error?.message || 'Error al restaurar la imagen');
    } finally {
      setResetting(false);
    }
  };

  return (
    <Card>
      <CardHeader
        title={item.title}
        subheader={item.description}
        action={
          <Typography variant="caption" sx={{ color: isCustom ? 'success.main' : 'text.disabled' }}>
            {isCustom ? 'Personalizada' : 'Predeterminada'}
          </Typography>
        }
      />
      <CardContent>
        <Box
          sx={{
            height: item.previewHeight,
            borderRadius: 1,
            overflow: 'hidden',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            bgcolor: 'background.neutral',
            border: (theme) => `1px dashed ${theme.vars.palette.divider}`,
          }}
        >
          <Box
            component="img"
            src={preview || image}
            alt={item.title}
            sx={{ width: 1, height: 1, objectFit: item.objectFit }}
          />
        </Box>

        <Typography variant="caption" sx={{ mt: 1.5, display: 'block', color: 'text.secondary' }}>
          {preview ? `Nueva: ${file?.name}` : item.recommended}
          {' · máx. 4 MB'}
        </Typography>

        <input
          ref={inputRef}
          type="file"
          accept="image/png,image/jpeg,image/webp"
          hidden
          onChange={handleSelect}
        />
      </CardContent>
      <CardActions sx={{ justifyContent: 'space-between', px: 2, pb: 2 }}>
        <Button
          size="small"
          color="inherit"
          startIcon={<Iconify icon="solar:upload-minimalistic-bold" />}
          onClick={() => inputRef.current?.click()}
          disabled={uploading || resetting}
        >
          Elegir imagen
        </Button>
        <Box sx={{ display: 'flex', gap: 1 }}>
          <LoadingButton
            size="small"
            color="error"
            variant="soft"
            onClick={handleReset}
            loading={resetting}
            disabled={uploading || (!isCustom && !file)}
          >
            Restaurar
          </LoadingButton>
          <LoadingButton
            size="small"
            variant="contained"
            onClick={handleUpload}
            loading={uploading}
            disabled={!file || resetting}
          >
            Subir
          </LoadingButton>
        </Box>
      </CardActions>
    </Card>
  );
}

// ----------------------------------------------------------------------

export function BrandView() {
  const { logoFull, logoMini, loginBg, isCustom } = useBrandImages();

  const images = { logo_full: logoFull, logo_mini: logoMini, login_bg: loginBg };
  const customs = {
    logo_full: isCustom.logoFull,
    logo_mini: isCustom.logoMini,
    login_bg: isCustom.loginBg,
  };

  return (
    <DashboardContent>
      <CustomBreadcrumbs
        heading="Imagenes de marca"
        links={[
          { name: 'Dashboard', href: paths.dashboard.root },
          { name: 'Mantenimiento' },
          { name: 'Imagenes de marca' },
        ]}
        sx={{ mb: { xs: 3, md: 5 } }}
      />

      <Typography variant="body2" sx={{ color: 'text.secondary', mb: 3 }}>
        Sube nuevas versiones del logo extendido, el logo corto y la imagen del login.
        Los cambios se reflejan en toda la aplicación (incluido el login público) al instante.
      </Typography>

      <Grid container spacing={3}>
        {IMAGE_ITEMS.map((item) => (
          <Grid key={item.type} xs={12} md={4}>
            <BrandImageCard
              item={item}
              image={images[item.type]}
              isCustom={customs[item.type]}
            />
          </Grid>
        ))}
      </Grid>
    </DashboardContent>
  );
}
