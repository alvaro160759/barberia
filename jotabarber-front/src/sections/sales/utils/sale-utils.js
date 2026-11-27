export const STATUS_LABELS = {
  CONFIRMED: 'Confirmada',
  DRAFT: 'Borrador',
  CANCELLED: 'Anulada',
};

export const money = (v) => `S/ ${Number(v ?? 0).toFixed(2)}`;
export const formatMoney = money;

export const formatDate = (value) => {
  if (!value) return '-';
  const date = new Date(value);
  return Number.isNaN(date.getTime()) ? '-' : date.toLocaleString('es-PE', { dateStyle: 'short', timeStyle: 'short' });
};

export const getCustomerName = (row) => {
  const name = [row?.customer_first_name, row?.customer_last_name]
    .filter((n) => typeof n === 'string' && n)
    .join(' ');
  return name || (row?.customer_document ? `Doc: ${row.customer_document}` : 'Cliente general');
};

export const getBarberName = (row) => {
  const name = [row?.barber_first_name, row?.barber_last_name]
    .filter((n) => typeof n === 'string' && n)
    .join(' ');
  return name || '-';
};

export const getItemPrice = (item) =>
  typeof item?.price === 'number' ? item.price : parseFloat(item?.price) || 0;

// Solo métodos de pago disponibles para el POS (Efectivo y Yape)
export const filterPosPaymentMethods = (paymentMethods = []) =>
  paymentMethods.filter((m) => {
    const code = (m.code || '').toUpperCase();
    const name = (m.name || '').toUpperCase();
    return code === 'CASH' || code === 'YAPE' || name.includes('EFECTIVO') || name.includes('YAPE');
  });

// Total de la venta con la misma lógica de descuento que el POS
export const computeSaleTotal = (items = [], discountPercent = 0, discountAmount = 0) => {
  const subtotal = items.reduce((sum, s) => sum + getItemPrice(s) * (s.quantity || 1), 0);
  const dp = typeof discountPercent === 'number' ? discountPercent : parseFloat(discountPercent) || 0;
  const da = typeof discountAmount === 'number' ? discountAmount : parseFloat(discountAmount) || 0;
  const finalDiscount = Math.min(Math.max(subtotal * (dp / 100), da), subtotal);
  return Math.max(subtotal - finalDiscount, 0);
};

export const lineTotal = (qty, price, discount) =>
  Number(qty || 0) * Number(price || 0) - Number(discount || 0);

// Icono del método de pago (null si no tiene)
export const methodIcon = (m) => {
  const code = (m.code || '').toUpperCase();
  const name = (m.name || '').toUpperCase();
  // Yape es vertical (542x645), la moneda es cuadrada — ajustar altura para igualar tamaño visual
  if (code === 'YAPE' || name.includes('YAPE')) return { src: '/logo/yape.svg', height: 30 };
  if (code === 'CASH' || name.includes('EFECTIVO')) return { src: '/logo/moneda-peru.svg', height: 24 };
  return null;
};
