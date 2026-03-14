-- ══════════════════════════════════════════════════════════
--  CampusRide — Nhost / Hasura Database Setup
--  Run this in: Nhost Dashboard → Database → SQL Editor
-- ══════════════════════════════════════════════════════════

-- 1. Create the drivers table
CREATE TABLE IF NOT EXISTS drivers (
  id             UUID        DEFAULT gen_random_uuid() PRIMARY KEY,
  name           TEXT        NOT NULL,
  vehicle_number TEXT,
  route          TEXT,
  qr_code        TEXT        NOT NULL UNIQUE,
  is_active      BOOLEAN     DEFAULT true NOT NULL,
  created_at     TIMESTAMPTZ DEFAULT now() NOT NULL
);

-- 2. Index for fast QR code lookups (student app scans)
CREATE INDEX IF NOT EXISTS idx_drivers_qr_code   ON drivers (qr_code);
CREATE INDEX IF NOT EXISTS idx_drivers_is_active  ON drivers (is_active);


-- ══════════════════════════════════════════════════════════
--  Hasura Permissions Setup
--  Do this in: Hasura Console → Data → drivers → Permissions
-- ══════════════════════════════════════════════════════════
--
--  Role: "public"  (unauthenticated access for student app)
--
--  ✅ SELECT  — Allow, columns: id, name, vehicle_number, route, qr_code, is_active
--              Filter: { is_active: { _eq: true } }   ← students only see active drivers
--
--  ✅ INSERT  — Allow all columns  (admin creates drivers)
--
--  ✅ UPDATE  — Allow: is_active column only  (toggle on/off)
--
--  ✅ DELETE  — Allow  (admin deletes drivers)
--
-- ══════════════════════════════════════════════════════════
--
--  HOW IT WORKS:
--
--  Admin Panel (admin.html):
--    → INSERT new driver + qr_code into this table
--    → UPDATE is_active to deactivate/reactivate
--    → DELETE to remove permanently
--
--  Student App (index.html):
--    → SELECT WHERE qr_code = <scanned_code> AND is_active = true
--    → If found → ticket activates ✅
--    → If not found → "Invalid QR" error ❌
--
-- ══════════════════════════════════════════════════════════
