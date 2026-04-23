const router = require('express').Router();
const { body, validationResult } = require('express-validator');
const pool   = require('../db/pool');
const { requireAuth, requireRole } = require('../middleware/auth');
const { logAudit } = require('../middleware/audit');

router.use(requireAuth);

// ── GET /api/coupons ──────────────────────────────────────────────────────────
router.get('/', async (req, res, next) => {
  try {
    const { farmer_id, dealer_id, status, district, limit = 50, offset = 0 } = req.query;
    const params = [];
    const conditions = [];

    const effectiveFarmerId = req.user.role === 'farmer' ? req.user.id : farmer_id;
    const effectiveDealerId = req.user.role === 'dealer' ? req.user.id : dealer_id;

    if (effectiveFarmerId) { params.push(effectiveFarmerId); conditions.push('c.farmer_id = $' + params.length); }
    if (effectiveDealerId) { params.push(effectiveDealerId); conditions.push('c.dealer_id = $' + params.length); }
    if (status)            { params.push(status);            conditions.push('c.status = $'    + params.length); }
    if (district && req.user.role !== 'farmer') { params.push(district); conditions.push('c.district = $' + params.length); }

    const where = conditions.length ? 'WHERE ' + conditions.join(' AND ') : '';
    params.push(Number(limit), Number(offset));
    const limitIdx  = params.length - 1;
    const offsetIdx = params.length;

    const { rows } = await pool.query(
      'SELECT c.*, f.name AS farmer_name, d.name AS dealer_name, d.location AS dealer_location ' +
      'FROM coupons c ' +
      'LEFT JOIN farmers f ON f.id = c.farmer_id ' +
      'LEFT JOIN dealers d ON d.id = c.dealer_id ' +
      where + ' ' +
      'ORDER BY c.issued_at DESC ' +
      'LIMIT $' + limitIdx + ' OFFSET $' + offsetIdx,
      params
    );

    res.json({ coupons: rows });
  } catch (err) { next(err); }
});

// ── GET /api/coupons/:code ────────────────────────────────────────────────────
router.get('/:code', async (req, res, next) => {
  try {
    const { rows } = await pool.query(
      'SELECT c.*, f.name AS farmer_name, f.district AS farmer_district, ' +
      'd.name AS dealer_name, d.location AS dealer_location ' +
      'FROM coupons c ' +
      'JOIN farmers f ON f.id = c.farmer_id ' +
      'LEFT JOIN dealers d ON d.id = c.dealer_id ' +
      'WHERE c.code = $1',
      [req.params.code]
    );

    if (!rows[0]) return res.status(404).json({ error: 'Coupon not found' });
    const coupon = rows[0];

    if (req.user.role === 'dealer' && coupon.district !== req.user.district) {
      await pool.query(
        'INSERT INTO fraud_alerts (title, description, meta, priority, district, icon) VALUES ($1,$2,$3,$4,$5,$6)',
        [
          'Out-of-Zone QR Scan',
          'Coupon ' + coupon.code + ' scanned by dealer in ' + req.user.district + ', registered in ' + coupon.district,
          'Dealer: ' + req.user.id,
          'medium',
          req.user.district,
          '📍',
        ]
      );
      return res.status(403).json({ error: 'Out-of-zone scan blocked', code: 'OUT_OF_ZONE' });
    }

    if (coupon.status === 'redeemed') return res.status(409).json({ error: 'Coupon already redeemed', code: 'ALREADY_REDEEMED' });
    if (coupon.status === 'blocked')  return res.status(403).json({ error: 'Coupon is blocked', code: 'BLOCKED' });

    res.json({ coupon });
  } catch (err) { next(err); }
});

// ── POST /api/coupons/redeem ──────────────────────────────────────────────────
router.post('/redeem',
  requireRole('dealer'),
  body('coupon_code').notEmpty(),
  body('scan_lat').optional().isFloat(),
  body('scan_lng').optional().isFloat(),
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });

    const client = await pool.connect();
    try {
      await client.query('BEGIN');
      const { coupon_code, scan_lat, scan_lng } = req.body;

      const { rows } = await client.query('SELECT * FROM coupons WHERE code = $1 FOR UPDATE', [coupon_code]);
      const coupon = rows[0];

      if (!coupon) {
        await client.query('ROLLBACK');
        return res.status(404).json({ error: 'Coupon not found', success: false });
      }
      if (coupon.status !== 'issued') {
        await client.query('ROLLBACK');
        return res.status(409).json({ error: 'Coupon is ' + coupon.status, success: false });
      }

      await client.query("UPDATE coupons SET status='redeemed', redeemed_at=NOW() WHERE code=$1", [coupon_code]);
      await client.query(
        'INSERT INTO redemptions (coupon_code, dealer_id, farmer_id, success, scan_lat, scan_lng) VALUES ($1,$2,$3,TRUE,$4,$5)',
        [coupon_code, req.user.id, coupon.farmer_id, scan_lat || null, scan_lng || null]
      );
      await client.query('COMMIT');

      res.json({ success: true, coupon_code, farmer_id: coupon.farmer_id, input_type: coupon.input_type, quantity: coupon.quantity });
    } catch (err) {
      await client.query('ROLLBACK');
      next(err);
    } finally {
      client.release();
    }
  }
);

// ── POST /api/coupons/issue ───────────────────────────────────────────────────
router.post('/issue',
  requireRole('admin', 'district_officer'),
  body('farmer_id').notEmpty(),
  body('inputs').isArray({ min: 1 }),
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });

    try {
      const { farmer_id, inputs, dealer_id } = req.body;
      const { rows: farmerRows } = await pool.query('SELECT * FROM farmers WHERE id=$1', [farmer_id]);
      if (!farmerRows[0]) return res.status(404).json({ error: 'Farmer not found' });

      const farmer = farmerRows[0];
      const issued = [];

      for (const input of inputs) {
        const { rows: last } = await pool.query("SELECT code FROM coupons ORDER BY issued_at DESC LIMIT 1");
        const lastNum = last[0] ? parseInt(last[0].code.replace('FT-C', '')) : 9800;
        const code = 'FT-C' + (lastNum + 1);

        const { rows } = await pool.query(
          'INSERT INTO coupons (code, farmer_id, input_type, quantity, dealer_id, district, issued_by) VALUES ($1,$2,$3,$4,$5,$6,$7) RETURNING *',
          [code, farmer_id, input.input_type, input.quantity, dealer_id || null, farmer.district, req.user.id]
        );
        issued.push(rows[0]);
      }

      await logAudit(req.user.id, req.user.name, 'Coupons Issued', farmer_id, 'create');
      res.status(201).json({ issued });
    } catch (err) { next(err); }
  }
);

// ── PATCH /api/coupons/:code/block ────────────────────────────────────────────
router.patch('/:code/block',
  requireRole('admin'),
  async (req, res, next) => {
    try {
      const { rows } = await pool.query(
        "UPDATE coupons SET status='blocked' WHERE code=$1 RETURNING code, status",
        [req.params.code]
      );
      if (!rows[0]) return res.status(404).json({ error: 'Coupon not found' });
      await logAudit(req.user.id, req.user.name, 'Coupon Blocked', req.params.code, 'update');
      res.json({ coupon: rows[0] });
    } catch (err) { next(err); }
  }
);

module.exports = router;
