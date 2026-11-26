import axios, { endpoints } from 'src/utils/axios';

export const salesApi = {
  getAll: (params) => axios.get(endpoints.sales.root, { params }),
  getById: (id) => axios.get(endpoints.sales.detail(id)),
  create: (data) => axios.post(endpoints.sales.root, data),
  registerPayment: (saleId, data) => axios.post(endpoints.sales.payment(saleId), data),
  cancel: (id, reason) => axios.post(endpoints.sales.cancel(id), { reason }),
  update: (id, data) => axios.put(endpoints.sales.update(id), data),
  paymentTotals: (params) => axios.get(endpoints.sales.paymentTotals, { params }),
};
