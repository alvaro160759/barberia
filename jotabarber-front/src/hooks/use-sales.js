import { useState, useCallback } from 'react';

import { salesApi } from 'src/actions/sales';

export function useSales() {
  const [sales, setSales] = useState([]);
  const [loading, setLoading] = useState(true);
  const [totalSales, setTotalSales] = useState(0);
  const [todaySales, setTodaySales] = useState(0);
  const [methodTotals, setMethodTotals] = useState({});

  const fetchSales = useCallback(async ({ from, to, branchId } = {}) => {
    setLoading(true);
    try {
      const params = { per_page: 100 };
      if (from) params.from = from;
      if (to) params.to = to;
      if (branchId) params.branch_id = branchId;

      const [response, totalsRes] = await Promise.all([
        salesApi.getAll(params),
        salesApi.paymentTotals(params).catch(() => null),
      ]);
      setMethodTotals(totalsRes?.data?.data || {});
      const data = response?.data?.data?.data || response?.data?.data || response?.data || [];
      const items = Array.isArray(data?.data) ? data.data : Array.isArray(data) ? data : [];
      setSales(items);

      // Calcular KPIs (las ventas anuladas no suman)
      const active = items.filter((s) => s.status !== 'CANCELLED');
      setTotalSales(active.reduce((sum, s) => sum + Number(s.total_amount || 0), 0));

      const now = new Date();
      const todayStr = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`;
      setTodaySales(
        active
          .filter((s) => (s.sold_date || (s.sold_at_local || s.sold_at || '').slice(0, 10)) === todayStr)
          .reduce((sum, s) => sum + Number(s.total_amount || 0), 0)
      );
    } catch (err) {
      console.error('Error loading sales:', err);
    } finally {
      setLoading(false);
    }
  }, []);

  const fetchSaleDetail = useCallback(async (id) => {
    const response = await salesApi.getById(id);
    return response?.data?.data || response?.data || null;
  }, []);

  const cancelSale = useCallback(async (id, reason) => {
    await salesApi.cancel(id, reason);
  }, []);

  return {
    sales,
    loading,
    totalSales,
    todaySales,
    methodTotals,
    fetchSales,
    fetchSaleDetail,
    cancelSale,
  };
}
