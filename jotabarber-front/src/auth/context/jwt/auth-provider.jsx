import { useMemo, useEffect, useCallback } from 'react';

import { useSetState } from 'src/hooks/use-set-state';
import { prefetchNavMenu } from 'src/hooks/use-nav-menu';

import axios, { endpoints } from 'src/utils/axios';

import { AuthContext } from '../auth-context';
import { setSession, isValidToken } from './utils';

// ----------------------------------------------------------------------

export function AuthProvider({ children }) {
  const { state, setState } = useSetState({
    user: null,
    loading: true,
  });

  const checkUserSession = useCallback(async () => {
    try {
      const accessToken = localStorage.getItem('token');

      if (accessToken && isValidToken(accessToken)) {
        setSession(accessToken);

        // El header Authorization ya está configurado por setSession;
        // arrancar el menú en paralelo con /auth/me para evitar el waterfall.
        prefetchNavMenu();

        const res = await axios.get(endpoints.auth.me);

        const payload = res.data?.data ?? res.data;
        const { user } = payload;
        setState({ user: { ...user, accessToken }, loading: false });
      } else {
        setState({ user: null, loading: false });
      }
    } catch (error) {
      console.error('Error checking user session:', error);
      // Si hay error, limpiamos el token y establecemos usuario como null
      localStorage.removeItem('token');
      delete axios.defaults.headers.common.Authorization;
      setState({ user: null, loading: false });
    }
  }, [setState]);

  useEffect(() => {
    checkUserSession();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // ----------------------------------------------------------------------

  const checkAuthenticated = state.user ? 'authenticated' : 'unauthenticated';

  const status = state.loading ? 'loading' : checkAuthenticated;

  const memoizedValue = useMemo(
    () => ({
      user: state.user
        ? {
            ...state.user,
            role: state.user?.role ?? 'admin',
          }
        : null,
      checkUserSession,
      loading: status === 'loading',
      authenticated: status === 'authenticated',
      unauthenticated: status === 'unauthenticated',
    }),
    [checkUserSession, state.user, status]
  );

  return <AuthContext.Provider value={memoizedValue}>{children}</AuthContext.Provider>;
}
