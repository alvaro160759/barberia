import { getItemPrice } from './sale-utils';

// Resuelve el customer_id: usa el id si existe; si viene de apiperu (sin id),
// busca por documento en la lista local y solo crea el cliente si no existe.
export const resolveCustomerId = async ({ selectedClient, customers = [], createCustomer }) => {
  const customerId = selectedClient?.id ?? null;
  if (!selectedClient || customerId || !selectedClient.document_number) return customerId;

  const existingLocal = customers.find((c) => c.document_number === selectedClient.document_number);
  if (existingLocal) return existingLocal.id;

  const response = await createCustomer({
    document_type: selectedClient.document_type || 'DNI',
    document_number: selectedClient.document_number || null,
    first_name: selectedClient.first_name || selectedClient.full_name?.split(' ')[0] || 'Cliente',
    last_name: selectedClient.last_name || selectedClient.full_name?.split(' ').slice(1).join(' ') || null,
    phone: selectedClient.phone || null,
    email: selectedClient.email || null,
  });
  const created = response?.data?.data || response?.data || response;
  return created?.id ?? null;
};

// Reparte el descuento de la venta proporcionalmente entre las líneas (en centavos)
const allocateLineDiscounts = (lines, subtotalCents, discountCents) => {
  let allocatedCents = 0;
  return lines.map((line, index) => {
    const lineCents = line.priceCents * line.qty;
    let lineDiscountCents;
    if (index === lines.length - 1) {
      lineDiscountCents = discountCents - allocatedCents;
    } else {
      lineDiscountCents = subtotalCents > 0 ? Math.floor((discountCents * lineCents) / subtotalCents) : 0;
      allocatedCents += lineDiscountCents;
    }
    return (lineDiscountCents / 100).toFixed(2);
  });
};

// Construye el payload de POST /api/sales
export const buildSalePayload = ({
  customerId,
  selectedAppointment,
  notes,
  saleDate,
  addedItems,
  selectedBarber,
  discountPercent,
  discountAmount,
}) => {
  const subtotal = addedItems.reduce((sum, s) => sum + getItemPrice(s) * (s.quantity || 1), 0);
  const dp = typeof discountPercent === 'number' ? discountPercent : parseFloat(discountPercent) || 0;
  const da = typeof discountAmount === 'number' ? discountAmount : parseFloat(discountAmount) || 0;
  const finalDiscount = Math.min(Math.max(subtotal * (dp / 100), da), subtotal);

  const lines = addedItems.map((item) => ({
    item,
    qty: item.quantity || 1,
    priceCents: Math.round(getItemPrice(item) * 100),
  }));
  const subtotalCents = lines.reduce((sum, l) => sum + l.priceCents * l.qty, 0);
  const discountCents = Math.min(Math.round(finalDiscount * 100), subtotalCents);
  const discounts = allocateLineDiscounts(lines, subtotalCents, discountCents);

  const serviceLines = [];
  const productLines = [];
  lines.forEach((line, index) => {
    const lineDiscountAmount = discounts[index];
    if (line.item.itemType === 'product') {
      productLines.push({ product_id: line.item.id, quantity: line.qty, discount_amount: lineDiscountAmount });
    } else {
      serviceLines.push({
        service_id: line.item.id,
        barber_id: selectedBarber.id,
        quantity: line.qty,
        discount_amount: lineDiscountAmount,
      });
    }
  });

  return {
    operation_key: crypto.randomUUID(),
    customer_id: customerId,
    appointment_id: selectedAppointment ? Number(selectedAppointment.id) : null,
    notes: notes || null,
    sold_at: saleDate || null,
    services: serviceLines,
    products: productLines,
  };
};
