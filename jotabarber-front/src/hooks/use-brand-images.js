import { useState, useEffect } from 'react';

import { CONFIG } from 'src/config-global';
import ImgLogin from 'src/assets/img/fondo.png';
import { loadBrandImages, getCachedBrandImages, onBrandImagesChanged } from 'src/api/brand';

// ----------------------------------------------------------------------
// Resuelve las imagenes de marca: si el admin subio una version al API se
// usa esa URL; si no, se usa el asset local empaquetado.

const FALLBACKS = {
  logo_full: `${CONFIG.site.basePath}/logo/logo-jota-extendido.webp`,
  logo_mini: `${CONFIG.site.basePath}/logo/logo-jota.webp`,
  login_bg: ImgLogin,
};

function resolve(map) {
  return {
    logoFull: map.logo_full || FALLBACKS.logo_full,
    logoMini: map.logo_mini || FALLBACKS.logo_mini,
    loginBg: map.login_bg || FALLBACKS.login_bg,
    isCustom: {
      logoFull: Boolean(map.logo_full_custom),
      logoMini: Boolean(map.logo_mini_custom),
      loginBg: Boolean(map.login_bg_custom),
    },
  };
}

export function useBrandImages() {
  const [images, setImages] = useState(() => resolve(getCachedBrandImages()));

  useEffect(() => {
    let alive = true;
    const apply = (map) => {
      if (alive) setImages(resolve(map || {}));
    };

    loadBrandImages().then(apply);

    const unsubscribe = onBrandImagesChanged(() => {
      loadBrandImages(true).then(apply);
    });

    return () => {
      alive = false;
      unsubscribe();
    };
  }, []);

  return images;
}
