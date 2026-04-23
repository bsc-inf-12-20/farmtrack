require('dotenv').config({ path: require('path').join(__dirname, '../../.env') });
const pool = require('./pool');

const schema = `
-- ── Users (admin + district officers) ────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email       TEXT UNIQUE NOT NULL,
  password    TEXT NOT NULL,
  name        TEXT NOT NULL,
  role        TEXT NOT NULL CHECK (role IN ('admin','district_officer','data_entry')),
  district    TEXT,
  active      BOOLEAN DEFAULT TRUE,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ── Dealers ───────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS dealers (
  id          TEXT PRIMARY KEY,           -- e.g. MZ-0041
  name        TEXT NOT NULL,
  district    TEXT NOT NULL,
  location    TEXT NOT NULL,
  phone       TEXT NOT NULL,
  pin_hash    TEXT NOT NULL,
  quota       INT NOT NULL DEFAULT 1000,
  status      TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','flagged','suspended')),
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ── Farmers ───────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS farmers (
  id            TEXT PRIMARY KEY,          -- e.g. FT-204812
  name          TEXT NOT NULL,
  district      TEXT NOT NULL,
  village       TEXT NOT NULL,
  ta            TEXT,
  phone         TEXT UNIQUE NOT NULL,
  nid           TEXT UNIQUE,
  farm_size_ha  NUMERIC(6,2) NOT NULL DEFAULT 1.0,
  primary_crop  TEXT DEFAULT 'Maize',
  gps_lat       NUMERIC(10,7),
  gps_lng       NUMERIC(10,7),
  season        TEXT NOT NULL DEFAULT '2024/25',
  status        TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('verified','pending','flagged')),
  registered_by UUID REFERENCES users(id),
  created_at    TIMESTAMPTZ DEFAULT NOW()
);

-- ── OTP store ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS otps (
  phone       TEXT PRIMARY KEY,
  code        TEXT NOT NULL,
  expires_at  TIMESTAMPTZ NOT NULL,
  attempts    INT DEFAULT 0
);

-- ── Coupons ───────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS coupons (
  code          TEXT PRIMARY KEY,          -- e.g. FT-C9812
  farmer_id     TEXT NOT NULL REFERENCES farmers(id),
  input_type    TEXT NOT NULL,
  quantity      TEXT NOT NULL,
  dealer_id     TEXT REFERENCES dealers(id),
  district      TEXT NOT NULL,
  status        TEXT NOT NULL DEFAULT 'issued' CHECK (status IN ('issued','redeemed','blocked','pending')),
  issued_by     UUID REFERENCES users(id),
  redeemed_at   TIMESTAMPTZ,
  issued_at     TIMESTAMPTZ DEFAULT NOW()
);

-- ── Redemptions ───────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS redemptions (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  coupon_code TEXT NOT NULL REFERENCES coupons(code),
  dealer_id   TEXT NOT NULL REFERENCES dealers(id),
  farmer_id   TEXT NOT NULL REFERENCES farmers(id),
  success     BOOLEAN NOT NULL,
  fail_reason TEXT,
  scan_lat    NUMERIC(10,7),
  scan_lng    NUMERIC(10,7),
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ── Stock ─────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS stock (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  warehouse   TEXT NOT NULL,
  district    TEXT NOT NULL,
  input_type  TEXT NOT NULL,
  unit        TEXT NOT NULL DEFAULT 't',
  available   INT NOT NULL DEFAULT 0,
  allocated   INT NOT NULL DEFAULT 0,
  total       INT NOT NULL DEFAULT 0,
  updated_at  TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(warehouse, input_type)
);

-- ── Fraud alerts ──────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS fraud_alerts (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title       TEXT NOT NULL,
  description TEXT NOT NULL,
  meta        TEXT,
  priority    TEXT NOT NULL DEFAULT 'medium' CHECK (priority IN ('high','medium','low')),
  district    TEXT NOT NULL,
  icon        TEXT DEFAULT '⚠️',
  status      TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open','resolved','investigating')),
  resolved_by UUID REFERENCES users(id),
  resolved_at TIMESTAMPTZ,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ── Audit log ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS audit_log (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  action      TEXT NOT NULL,
  user_id     UUID REFERENCES users(id),
  user_name   TEXT NOT NULL,
  target      TEXT NOT NULL,
  type        TEXT NOT NULL CHECK (type IN ('create','update','export','delete')),
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ── Indexes ───────────────────────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_farmers_district  ON farmers(district);
CREATE INDEX IF NOT EXISTS idx_farmers_status    ON farmers(status);
CREATE INDEX IF NOT EXISTS idx_farmers_phone     ON farmers(phone);
CREATE INDEX IF NOT EXISTS idx_coupons_farmer    ON coupons(farmer_id);
CREATE INDEX IF NOT EXISTS idx_coupons_dealer    ON coupons(dealer_id);
CREATE INDEX IF NOT EXISTS idx_coupons_status    ON coupons(status);
CREATE INDEX IF NOT EXISTS idx_redemptions_dealer ON redemptions(dealer_id);
CREATE INDEX IF NOT EXISTS idx_fraud_status      ON fraud_alerts(status);
CREATE INDEX IF NOT EXISTS idx_audit_created     ON audit_log(created_at DESC);
`;

async function migrate() {
  const client = await pool.connect();
  try {
    await client.query(schema);
    console.log('✅ Migration complete');
  } finally {
    client.release();
    await pool.end();
  }
}

migrate().catch(err => { console.error('Migration failed:', err); process.exit(1); });
