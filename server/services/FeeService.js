'use strict';
/**
 * FeeService — cargo por servicio (comisión) configurable por evento.
 *
 * events.service_fee_type  : 'none' | 'fixed' | 'percent'
 * events.service_fee_value : fixed → Q por entrada · percent → % del subtotal
 *
 * El subtotal es el valor de las entradas DESPUÉS de descuentos.
 * Si el subtotal es 0 (cortesía / descuento 100%) no se cobra comisión.
 */

function round2(n) {
  return Math.round((Number(n) || 0) * 100) / 100;
}

function computeServiceFee(event, { subtotal, quantity }) {
  if (!event) return 0;
  const type  = event.service_fee_type;
  const value = Number(event.service_fee_value) || 0;
  const sub   = Number(subtotal) || 0;
  const qty   = parseInt(quantity, 10) || 0;
  if (value <= 0 || sub <= 0) return 0;
  if (type === 'fixed')   return round2(value * qty);
  if (type === 'percent') return round2(sub * value / 100);
  return 0;
}

module.exports = { computeServiceFee, round2 };
