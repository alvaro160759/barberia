// Permisos del usuario en la sucursal activa. useNavMenu los guarda en
// sessionStorage al cargar /api/auth/menu (se actualizan al cambiar de sede).

export function getPermissions() {
  try {
    const raw = sessionStorage.getItem('jota:permissions');
    const list = raw ? JSON.parse(raw) : [];
    return Array.isArray(list) ? list : [];
  } catch {
    return [];
  }
}

export function hasPermission(code) {
  return getPermissions().includes(code);
}

export function hasAnyPermission(codes) {
  const permissions = getPermissions();
  return codes.some((code) => permissions.includes(code));
}
