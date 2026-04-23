const router = require('express').Router();
const { body, query, validationResult } = require('express-validator');
const pool   = require('../db/pool');
const { requireAuth, requireRole } = require('../middleware/auth');
const { logAudit } = require('../middleware/audit');

// All farmer routes require auth
router.use(requireAuth);

// ── GET /api/farmers ──────────────────────────────────────────────────────────
// Admin / district officer: list farmers with search + filter
router.get('/', async (req, res, next) => {
  try {
    const { search = '', status, district, limit = 50, offset = 0 } = req.query;
    const params = [];
    const conditions = [];

    // District officers only see their district
    const effectiveDistrict = req.user.role === 'district_officer' ? req.user.district : district;

    if (search) {
      params.push(`%${search}%`);
      conditions.push(`(f.name ILIKE $${params.length} OR f.id ILIKE $${params.length} OR f.nid ILIKE $${params.length})`);
    }
    if (status) {
      params.push(status);
      conditions.push(`f.status = $${params.length}`);
    }
    if (effectiveDistrict) {
      params.push(effectiveDistrict);
      conditions.push(`f.district = $${params.length}`);
    }

    const where = conditions.length ? 'WHERE ' + conditions.join(' AND ') : '';
    params.push(Number(limit), Number(offset));

    const { rows } = await pool.query(`
      SELECT f.id, f.name, f.district, f.village, f.nid, f.phone,
             f.farm_size_ha, f.status, f.season, f.created_at
      FROM farmers f
      ${where}
      ORDER BY f.created_at DESC
      LIMIT $${params.length - 1} OFFSET $${params.length}
    `, params);

    const countParams = params.slice(0, -2);
    const { rows: countRows } = await pool.query(
      `SELECT COUNT(*) FROM farmers f ${where}`, countParams
    );

    res.json({ farmers: rows, total: parseInt(countRows[0].count) });
  } catch (err) { next(err); }
});

// ── GET /api/farmers/:id ──────────────────────────────────────────────────────
router.get('/:id', async (req, res, next) => {
  try {
    const { rows } = await pool.query('SELECT * FROM farmers WHERE id = $1', [req.params.id]);
    if (!rows[0]) return res.status(404).json({ error: 'Farmer not found' });

    // Farmers can only see themselves
    if (req.user.role === 'farmer' && req.user.id !== req.params.id) {
      return res.status(403).json({ error: 'Forbidden' });
    }

    const { rows: coupons } = await pool.query(
      'SELECT code, input_type, quantity, dealer_id, status, issued_at, redeemed_at FROM coupons WHERE farmer_id = $1',
      [req.params.id]
    );
    res.json({ farmer: rows[0], coupons });
  } catch (err) { next(err); }
});

// ── POST /api/farmers ─────────────────────────────────────────────────────────
// Admin / district officer registers a new farmer
router.post('/',
  requireRole('admin', 'district_officer', 'data_entry'),
  body('name').notEmpty().trim(),
  body('district').notEmpty(),
  body('village').notEmpty(),
  body('phone').notEmpty(),
  body('farm_size_ha').isFloat({ min: 0.1 }),
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });

    try {
      const { name, district, village, ta, phone, nid, farm_size_ha, primary_crop, gps_lat, gps_lng } = req.body;

      // Auto-generate farmer ID
      const { rows: last } = await pool.query("SELECT id FROM farmers ORDER BY created_at DESC LIMIT 1");
      const lastNum = last[0] ? parseInt(last[0].id.replace('FT-', '')) : 204812;
      const newId = `FT-${lastNum + 1}`;

      const { rows } = await pool.query(`
        INSERT INTO farmers (id, name, district, village, ta, phone, nid, farm_size_ha, primary_crop, gps_lat, gps_lng, registered_by)
        VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12)
        RETURNING *
      `, [newId, name, district, village, ta || null, phone, nid || null, farm_size_ha,
          primary_crop || 'Maize', gps_lat || null, gps_lng || null, req.user.id]);

      await logAudit(req.user.id, req.user.name, 'Farmer Registered', newId, 'create');
      res.status(201).json({ farmer: rows[0] });
    } catch (err) {
      if (err.code === '23505') return res.status(409).json({ error: 'Phone or NID already registered' });
      next(err);
    }
  }
);

// ── PATCH /api/farmers/:id/status ─────────────────────────────────────────────
router.patch('/:id/status',
  requireRole('admin', 'district_officer'),
  body('status').isIn(['verified', 'pending', 'flagged']),
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });

    try {
      const { rows } = await pool.query(
        'UPDATE farmers SET status=$1 WHERE id=$2 RETURNING id, name, status',
        [req.body.status, req.params.id]
      );
      if (!rows[0]) return res.status(404).json({ error: 'Farmer not found' });
      await logAudit(req.user.id, req.user.name, 'Farmer Status Updated', req.params.id, 'update');
      res.json({ farmer: rows[0] });
    } catch (err) { next(err); }
  }
);

module.exports = router;
