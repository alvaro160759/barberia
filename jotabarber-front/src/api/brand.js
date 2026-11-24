import axios from 'src/utils/axios';

export const BRAND_TYPES = ['logo_full', 'logo_mini', 'login_bg'];

const CACHE_KEY = 'jota_brand_images';
const EVENT = 'jota:brand-changed';

let memoryCache = null;
let inflight = null;

function readCache() {
  try {
    return JSON.parse(sessionStorage.getItem(CACHE_KEY));
  } catch {
    return null;
  }
}

function writeCache(map) {
  memoryCache = map;
  try {
    sessionStorage.setItem(CACHE_KEY, JSON.stringify(map));
  } catch {
    // sessionStorage no disponible
  }
}

// Descarga las imagenes de marca publicadas en el API. Devuelve un mapa
// { logo_full, logo_mini, login_bg } con URLs absolutas o null si no hay
// imagen subida (el consumidor usa su fallback local).
export function loadBrandImages(force = false) {
  if (!force && memoryCache) return Promise.resolve(memoryCache);
  if (!force && inflight) return inflight;

  inflight = axios
    .get('/api/public/brand')
    .then((res) => {
      const data = res.data?.data ?? {};
      const map = {};
      BRAND_TYPES.forEach((type) => {
        map[type] = data[type] || null;
        map[`${type}_custom`] = Boolean(data[`${type}_custom`]);
      });
      writeCache(map);
      return map;
    })
    .catch(() => memoryCache || readCache() || {})
    .finally(() => {
      inflight = null;
    });

  return inflight;
}

export function getCachedBrandImages() {
  return memoryCache || readCache() || {};
}

// Llamar despues de subir/restaurar una imagen desde el admin.
export async function refreshBrandImages() {
  memoryCache = null;
  try {
    sessionStorage.removeItem(CACHE_KEY);
  } catch {
    // ignore
  }
  const map = await loadBrandImages(true);
  window.dispatchEvent(new Event(EVENT));
  return map;
}

export const brandApi = {
  images: '/api/public/brand',
  upload: '/api/brand/upload',
  reset: (type) => `/api/brand/${type}`,
};

export function onBrandImagesChanged(handler) {
  window.addEventListener(EVENT, handler);
  return () => window.removeEventListener(EVENT, handler);
}
