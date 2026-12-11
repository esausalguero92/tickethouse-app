-- ════════════════════════════════════════════════════════════════════
-- Comisión / cargo por servicio configurable por evento
-- Ejecutar en Supabase → SQL Editor (idempotente).
--
--   service_fee_type  : 'none' | 'fixed' | 'percent'
--   service_fee_value : fixed   → Q por entrada
--                       percent → % sobre el subtotal (después de descuento)
--   orders.service_fee_gtq : comisión cobrada en esa orden (separada de amount_usd,
--                            que sigue siendo solo el valor de las entradas)
-- ════════════════════════════════════════════════════════════════════

ALTER TABLE events
  ADD COLUMN IF NOT EXISTS service_fee_type  TEXT          NOT NULL DEFAULT 'none',
  ADD COLUMN IF NOT EXISTS service_fee_value NUMERIC(10,2) NOT NULL DEFAULT 0;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'events_service_fee_type_chk') THEN
    ALTER TABLE events ADD CONSTRAINT events_service_fee_type_chk
      CHECK (service_fee_type IN ('none', 'fixed', 'percent'));
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'events_service_fee_value_chk') THEN
    ALTER TABLE events ADD CONSTRAINT events_service_fee_value_chk
      CHECK (service_fee_value >= 0 AND (service_fee_type <> 'percent' OR service_fee_value <= 100));
  END IF;
END $$;

ALTER TABLE orders
  ADD COLUMN IF NOT EXISTS service_fee_gtq NUMERIC(10,2) NOT NULL DEFAULT 0;
