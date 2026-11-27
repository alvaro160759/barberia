import { useState, useCallback } from 'react';

import axios, { endpoints } from 'src/utils/axios';

import { toast } from 'src/components/snackbar';

// Carga el bootstrap del POS (servicios, productos, empleados, clientes,
// métodos de pago y citas del día). El consumidor distribuye `data` donde necesite.
export function usePosBootstrap() {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);

  const loadBootstrap = useCallback(async () => {
    setLoading(true);
    try {
      const response = await axios.get(endpoints.pos.bootstrap);
      const d = response.data?.data || {};
      setData(d);
      return d;
    } catch (error) {
      console.error('Error loading POS bootstrap:', error);
      toast.error('No se pudieron cargar los datos iniciales');
      return null;
    } finally {
      setLoading(false);
    }
  }, []);

  return { data, loading, loadBootstrap };
}
