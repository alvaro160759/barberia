import { useState, useCallback } from 'react';

import { appointmentsApi } from 'src/actions/appointments';

export function useConfirmedAppointments() {
  const [appointments, setAppointments] = useState([]);
  const [loading, setLoading] = useState(false);

  const fetchConfirmedAppointments = useCallback(async () => {
    setLoading(true);
    try {
      const todayStr = new Date().toISOString().split('T')[0];
      const response = await appointmentsApi.getAppointments({
        status: 'CONFIRMED',
        from: todayStr,
        to: todayStr,
        per_page: 100,
      });
      const data = response?.data?.data?.data || response?.data?.data || [];
      setAppointments(Array.isArray(data) ? data : []);
    } catch (err) {
      console.error('Error loading confirmed appointments:', err);
    } finally {
      setLoading(false);
    }
  }, []);

  return { appointments, loading, fetchConfirmedAppointments };
}
