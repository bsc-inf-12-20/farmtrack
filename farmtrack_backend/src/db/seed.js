require('dotenv').config({ path: require('path').join(__dirname, '../../.env') });
const bcrypt = require('bcryptjs');
const pool   = require('./pool');

async function seed() {
  const client = await pool.connect();
  try {
    await client.query('BEGIN');

    // ── Admin user ────────────────────────────────────────────────────────────
    const adminHash = await bcrypt.hash(process.env.ADMIN_SEED_PASSWORD || 'Admin@1234', 10);
    await client.query(`
      INSERT INTO users (email, password, name, role)
      VALUES ($1, $2, 'James Mwale', 'admin')
      ON CONFLICT (email) DO NOTHING
    `, [process.env.ADMIN_SEED_EMAIL || 'admin@moa.gov.mw', adminHash]);

    // ── District officers ─────────────────────────────────────────────────────
    const officers = [
      ['sarah.banda@moa.gov.mw',   'Sarah Banda',    'Zomba'],
      ['grace.phiri@moa.gov.mw',   'Grace Phiri',    'Lilongwe'],
      ['alice.chirwa@moa.gov.mw',  'Alice Chirwa',   'Mzuzu'],
      ['peter.tembo@moa.gov.mw',   'Peter Tembo',    'Dedza'],
      ['david.nyirenda@moa.gov.mw','David Nyirenda', 'Salima'],
      ['ruth.gondwe@moa.gov.mw',   'Ruth Gondwe',    'Mangochi'],
      ['moses.kamanga@moa.gov.mw', 'Moses Kamanga',  'Kasungu'],
    ];
    const officerHash = await bcrypt.hash('Officer@1234', 10);
    for (const [email, name, district] of officers) {
      await client.query(`
        INSERT INTO users (email, password, name, role, district)
        VALUES ($1, $2, $3, 'district_officer', $4)
        ON CONFLICT (email) DO NOTHING
      `, [email, officerHash, name, district]);
    }

    // ── Dealers ───────────────────────────────────────────────────────────────
    const dealers = [
      ['MZ-0041','Zomba Agro Supplies',  'Zomba',    'Zomba Market, Shop 4',  '+265 888 001 234', 1500],
      ['MZ-0042','Chikwawa Inputs Ltd',  'Chikwawa', 'Chikwawa Boma',         '+265 888 005 678', 1200],
      ['MZ-0043','Southern Agro Centre', 'Blantyre', 'Blantyre Road',         '+265 888 009 012', 2500],
      ['MZ-0044','Mzuzu Farm Supplies',  'Mzuzu',    'Mzuzu City Centre',     '+265 888 013 456', 1000],
      ['MZ-0045','Kasungu Agro Hub',     'Kasungu',  'Kasungu Boma',          '+265 888 017 890', 800],
      ['MZ-0046','Lilongwe Farm Depot',  'Lilongwe', 'Area 25, Lilongwe',     '+265 888 021 234', 4000],
    ];
    const dealerPinHash = await bcrypt.hash('123456', 10);
    for (const [id, name, district, location, phone, quota] of dealers) {
      await client.query(`
        INSERT INTO dealers (id, name, district, location, phone, pin_hash, quota)
        VALUES ($1, $2, $3, $4, $5, $6, $7)
        ON CONFLICT (id) DO NOTHING
      `, [id, name, district, location, phone, dealerPinHash, quota]);
    }

    // ── Farmers ───────────────────────────────────────────────────────────────
    const farmers = [
      ['FT-204812','Agnes Phiri',    'Zomba',    'Chikwawa',  '+265 999 100 001','49203821',1.5,'verified'],
      ['FT-204799','John Banda',     'Lilongwe', 'Area 25',   '+265 999 100 002','38201745',2.0,'verified'],
      ['FT-204754','Mary Tembo',     'Mzuzu',    'Ekwendeni', '+265 999 100 003','50192038',1.0,'pending'],
      ['FT-204731','Peter Chirwa',   'Kasungu',  'Kasungu TA','+265 999 100 004',null,      1.2,'flagged'],
      ['FT-204720','Grace Mbewe',    'Salima',   'Salima Bay', '+265 999 100 005','41087623',0.8,'verified'],
      ['FT-204710','Samuel Nyirenda','Dedza',    'Dedza Boma','+265 999 100 006','33019284',1.8,'verified'],
      ['FT-204698','Esther Gondwe',  'Blantyre', 'Ndirande',  '+265 999 100 007','47201938',1.1,'pending'],
      ['FT-204681','David Kamanga',  'Mangochi', 'Mangochi',  '+265 999 100 008','52018374',2.2,'verified'],
    ];
    for (const [id, name, district, village, phone, nid, size, status] of farmers) {
      await client.query(`
        INSERT INTO farmers (id, name, district, village, phone, nid, farm_size_ha, status)
        VALUES ($1,$2,$3,$4,$5,$6,$7,$8)
        ON CONFLICT (id) DO NOTHING
      `, [id, name, district, village, phone, nid, size, status]);
    }

    // ── Coupons ───────────────────────────────────────────────────────────────
    const coupons = [
      ['FT-C9812','FT-204812','Urea Fertilizer', '50 kg','MZ-0041','Zomba',   'redeemed'],
      ['FT-C9813','FT-204812','Maize Seed',       '5 kg', 'MZ-0041','Zomba',   'redeemed'],
      ['FT-C9814','FT-204812','CAN Fertilizer',   '50 kg','MZ-0041','Zomba',   'issued'],
      ['FT-C9801','FT-204799','Urea Fertilizer',  '50 kg','MZ-0046','Lilongwe','issued'],
      ['FT-C9800','FT-204799','Maize Seed',        '5 kg','MZ-0046','Lilongwe','redeemed'],
      ['FT-C9790','FT-204754','Urea Fertilizer',  '50 kg','MZ-0044','Mzuzu',   'pending'],
      ['FT-C9780','FT-204731','Urea Fertilizer',  '50 kg','MZ-0045','Kasungu', 'blocked'],
      ['FT-C9770','FT-204720','CAN Fertilizer',   '50 kg','MZ-0041','Salima',  'issued'],
    ];
    for (const [code, farmerId, inputType, qty, dealerId, district, status] of coupons) {
      await client.query(`
        INSERT INTO coupons (code, farmer_id, input_type, quantity, dealer_id, district, status)
        VALUES ($1,$2,$3,$4,$5,$6,$7)
        ON CONFLICT (code) DO NOTHING
      `, [code, farmerId, inputType, qty, dealerId, district, status]);
    }

    // ── Stock ─────────────────────────────────────────────────────────────────
    const stock = [
      ['Lilongwe Central WH','Lilongwe','Urea Fertilizer', 't',  12400,18000,18000],
      ['Lilongwe Central WH','Lilongwe','Maize Seed',      'kg', 85000,120000,120000],
      ['Blantyre WH',        'Blantyre','Urea Fertilizer', 't',  8200, 11000,11000],
      ['Blantyre WH',        'Blantyre','CAN Fertilizer',  't',  3100, 9000, 9000],
      ['Mzuzu WH',           'Mzuzu',   'Urea Fertilizer', 't',  2100, 7000, 7000],
      ['Kasungu WH',         'Kasungu', 'Urea Fertilizer', 't',  800,  5000, 5000],
      ['Zomba WH',           'Zomba',   'Herbicide Sachets','',  24000,32000,32000],
      ['Salima WH',          'Salima',  'Maize Seed',      'kg', 18000,40000,40000],
    ];
    for (const [wh, district, inputType, unit, avail, alloc, total] of stock) {
      await client.query(`
        INSERT INTO stock (warehouse, district, input_type, unit, available, allocated, total)
        VALUES ($1,$2,$3,$4,$5,$6,$7)
        ON CONFLICT (warehouse, input_type) DO NOTHING
      `, [wh, district, inputType, unit, avail, alloc, total]);
    }

    // ── Fraud alerts ──────────────────────────────────────────────────────────
    const fraudAlerts = [
      ['Duplicate NID Detected',    'National ID used across 3 farmer registrations','Today 09:14 · Auto-flagged','high',  'Kasungu','⚠️'],
      ['Out-of-Zone QR Scan',       'Coupon FT-C9812 scanned 140km from farm GPS',   'Today 07:52 · Auto-blocked','medium','Mzuzu',  '📍'],
      ['Dealer Overstocking Claim', 'Dealer MZ-0044 claimed 340% above quota',       'Yesterday · Under review',  'medium','Mzuzu',  '🏪'],
      ['Ghost Farmer Registration', 'GPS coordinates match 12 different registrations','Yesterday · Flagged',     'high',  'Salima', '👤'],
    ];
    for (const [title, desc, meta, priority, district, icon] of fraudAlerts) {
      await client.query(`
        INSERT INTO fraud_alerts (title, description, meta, priority, district, icon)
        VALUES ($1,$2,$3,$4,$5,$6)
      `, [title, desc, meta, priority, district, icon]);
    }

    // ── Audit log ─────────────────────────────────────────────────────────────
    const auditEntries = [
      ['Farmer Registered',    'James Mwale','FT-204812','create'],
      ['Coupon Issued',        'Sarah Banda','FT-C9812', 'create'],
      ['Fraud Flag Resolved',  'James Mwale','Alert #31','update'],
      ['Farmer Status Updated','Grace Phiri','FT-204731','update'],
      ['Report Exported',      'James Mwale','Q1 Report','export'],
    ];
    for (const [action, userName, target, type] of auditEntries) {
      await client.query(`
        INSERT INTO audit_log (action, user_name, target, type)
        VALUES ($1,$2,$3,$4)
      `, [action, userName, target, type]);
    }

    await client.query('COMMIT');
    console.log('✅ Seed complete');
  } catch (err) {
    await client.query('ROLLBACK');
    throw err;
  } finally {
    client.release();
    await pool.end();
  }
}

seed().catch(err => { console.error('Seed failed:', err); process.exit(1); });
