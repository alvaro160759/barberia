import { useState, useEffect, useCallback } from 'react';

import { paths } from 'src/routes/paths';

import axios, { endpoints } from 'src/utils/axios';

import { Iconify } from 'src/components/iconify';

// ----------------------------------------------------------------------
// Los items de menu_items del API traen `code` y `route` cortas; aquí se
// traduce cada code a la ruta real del front y a un icono de Iconify.
// Los codes sin página en el front (inventory, audit, ...) se omiten.

const NAV_ICONS = {
  dashboard: 'solar:home-angle-bold',
  branches: 'solar:buildings-2-bold',
  users: 'solar:users-group-rounded-bold',
  roles: 'solar:shield-keyhole-bold',
  employees: 'solar:scissors-bold',
  schedules: 'solar:clock-circle-bold',
  customers: 'solar:user-rounded-bold',
  services: 'solar:magic-stick-3-bold',
  products: 'solar:box-bold',
  appointments: 'solar:calendar-mark-bold',
  appointments_own: 'solar:calendar-mark-bold',
  sales: 'solar:cart-large-bold',
  cash: 'solar:safe-square-bold',
  expenses: 'solar:bill-list-bold',
  commissions: 'solar:hand-money-bold',
  commissions_own: 'solar:hand-money-bold',
  reports: 'solar:chart-2-bold',
  brand: 'solar:gallery-bold',
  inventory: 'solar:archive-bold',
  audit: 'solar:clipboard-check-bold',
};

const PATH_BY_CODE = {
  dashboard: paths.dashboard.root,
  branches: paths.dashboard.maintenance.branches.root,
  users: paths.dashboard.maintenance.users.root,
  roles: paths.dashboard.maintenance.roles.root,
  employees: paths.dashboard.maintenance.employees.root,
  schedules: paths.dashboard.schedules.root,
  customers: paths.dashboard.maintenance.customers.root,
  services: paths.dashboard.maintenance.services.root,
  products: paths.dashboard.maintenance.products.root,
  appointments: paths.dashboard.appointments.root,
  appointments_own: paths.dashboard.appointments.root,
  sales: paths.dashboard.sales.root,
  cash: paths.dashboard.sales.cashHistory,
  expenses: paths.dashboard.sales.expenses,
  commissions: paths.dashboard.reports.commission,
  commissions_own: paths.dashboard.reports.commission,
  reports: paths.dashboard.reports.incomeExpense,
  brand: paths.dashboard.maintenance.brand,
};

const FALLBACK_ICON = 'solar:widget-5-bold';

// ----------------------------------------------------------------------
// Prefetch: AuthProvider lo dispara en paralelo con /auth/me para que el
// menú ya esté listo (o casi) cuando el layout monte. Solo aplica a la
// carga inicial; los refetch por cambio de sucursal siempre van a la red.

let menuPrefetchPromise = null;

export function prefetchNavMenu() {
  if (!menuPrefetchPromise) {
    menuPrefetchPromise = axios
      .get(endpoints.auth.menu)
      .then((res) => res.data?.data ?? {})
      .catch(() => ({}));
  }
  return menuPrefetchPromise;
}

// ----------------------------------------------------------------------

function toNavItem(item, seenPaths) {
  const path = PATH_BY_CODE[item.code];

  // Varios codes pueden resolver a la misma ruta (ej: appointments y
  // appointments_own para un admin) — se muestra solo el primero.
  if (!path || seenPaths.has(path)) return null;
  seenPaths.add(path);

  const children = (item.children || [])
    .map((child) => toNavItem(child, seenPaths))
    .filter(Boolean);

  return {
    title: item.label,
    path,
    icon: <Iconify icon={NAV_ICONS[item.code] || FALLBACK_ICON} />,
    ...(children.length ? { children } : {}),
  };
}

// ----------------------------------------------------------------------

export function useNavMenu() {
  const [state, setState] = useState({
    navData: null,
    permissions: [],
    loading: true,
  });

  const loadMenu = useCallback(async (usePrefetch = true) => {
    try {
      let payload;
      if (usePrefetch && menuPrefetchPromise) {
        payload = await menuPrefetchPromise;
        menuPrefetchPromise = null;
      } else {
        const res = await axios.get(endpoints.auth.menu);
        payload = res.data?.data ?? {};
      }
      const menu = Array.isArray(payload.menu) ? payload.menu : [];

      const permissions = Array.isArray(payload.permissions) ? payload.permissions : [];
      sessionStorage.setItem('jota:permissions', JSON.stringify(permissions));

      const seenPaths = new Set();
      const roots = menu.map((item) => toNavItem(item, seenPaths)).filter(Boolean);

      setState({
        navData: roots.length ? [{ items: roots }] : [],
        permissions,
        loading: false,
      });
    } catch (error) {
      console.error('Error fetching nav menu:', error);
      setState({ navData: [], permissions: [], loading: false });
    }
  }, []);

  useEffect(() => {
    loadMenu();
  }, [loadMenu]);

  // Refrescar cuando cambia la sucursal activa (los roles pueden variar por sede)
  useEffect(() => {
    const handler = () => loadMenu(false);
    window.addEventListener('jota:branch-changed', handler);
    return () => window.removeEventListener('jota:branch-changed', handler);
  }, [loadMenu]);

  return { ...state, refreshMenu: loadMenu };
}
