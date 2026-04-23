const router = require('express').Router();
const bcrypt = require('bcryptjs');
const { body, validationResult } = require('express-validator');
const pool   = require('../db/pool');
const { requireAuth, requireRole } = require('../middleware/auth');
const { logAudit } = require('../middleware/audit');

router.use(requireAuth);

// ── GET /api/dealers ──────────────────────────────────────────────────────────
router.get('/', async (req, res, next) => {
  try {
    const { search = '', district, status, limit = 50, offset = 0 } = req.query;
    const params = [];
    const conditions = [];

    if (search) {
      params.push(`%${search}%`);
      conditions.push(`(d.name ILIKE $${params.length} OR d.id ILIKE $${params.length} OR d.district ILIKE $${params.length})`);
    }
    if (district) { params.push(district); conditions.push(`d.district = $${params.length}`); }
    if (status)   { params.push(status);   conditions.push(`d.status = $${params.length}`); }

    const where = conditions.length ? 'WHERE ' + conditions.join(' AND ') : '';
    params.push(Number(limit), Number(offset));

    const { rows } = await pool.query(`
      SELECT d.id, d.name, d.district, d.location, d.phone, d.quota, d.status,
             COUNT(r.id) FILTER (WHERE r.success) AS coupons_processed
      FROM dealers d
      LEFT JOIN redemptions r ON r.dealer_id = d.id
      ${where}
      GROUP BY d.id
      ORDER BY d.name
      LIMIT $${params.length - 1} OFFSET $${params.length}
    `, params);

    res.json({ dealers: rows });
  } catch (err) { next(err); }
});

// ── GET /api/dealers/:id ──────────────────────────────────────────────────────
router.get('/:id', async (req, res, next) => {
  try {
    const { rows } = await pool.query(`
      SELECT d.id, d.name, d.district, d.location, d.phone, d.quota, d.status,
             COUNT(r.id) FILTER (WHERE r.success) AS coupons_processed
      FROM dealers d
      LEFT JOIN redemptions r ON r.dealer_id = d.id
      WHERE d.id = $1
      GROUP BY d.id
    `, [req.params.id]);

    if (!rows[0]) return res.status(404).json({ error: 'Dealer not found' });
    res.json({ dealer: rows[0] });
  } catch (err) { next(err); }
});

// ── POST /api/dealers ─────────────────────────────────────────────────────────
router.post('/',
  requireRole('admin'),
  body('id').notEmpty().matches(/^[A-Z]{2}-\d{4}$/),
  body('name').notEmpty(),
  body('district').notEmpty(),
  body('location').notEmpty(),
  body('phone').notEmpty(),
  body('pin').isLength({ min: 6, max: 6 }),
  body('quota').isInt({ min: 1 }),
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });

    try {
      const { id, name, district, location, phone, pin, quota } = req.body;
      const pinHash = await bcrypt.hash(pin, 10);

      const { rows } = await pool.query(`
        INSERT INTO dealers (id, name, district, location, phone, pin_hash, quota)
        VALUES ($1,$2,$3,$4,$5,$6,$7) RETURNING id, name, district, location, phone, quota, status
      `, [id, name, district, location, phone, pinHash, quota]);

      await logAudit(req.user.id, req.user.name, 'Dealer Registered', id, 'create');
      res.status(201).json({ dealer: rows[0] });
    } catch (err) {
      if (err.code === '23505') return res.status(409).json({ error: 'Dealer ID already exists' });
      next(err);
    }
  }
);

// ── PATCH /api/dealers/:id/status ─────────────────────────────────────────────
router.patch('/:id/status',
  requireRole('admin'),
  body('status').isIn(['active', 'flagged', 'suspended']),
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });

    try {
      const { rows } = await pool.query(
        'UPDATE dealers SET status=$1 WHERE id=$2 RETURNING id, name, status',
        [req.body.status, req.params.id]
      );
      if (!rows[0]) return res.status(404).json({ error: 'Dealer not found' });
      await logAudit(req.user.id, req.user.name, `Dealer ${req.body.status}`, req.params.id, 'update');
      res.json({ dealer: rows[0] });
    } catch (err) { next(err); }
  }
);

// ── GET /api/dealers/:id/history ──────────────────────────────────────────────
router.get('/:id/history', async (req, res, next) => {
  try {
    // Dealers can only see their own history
    if (req.user.role === 'dealer' && req.user.id !== req.params.id) {
      return res.status(403).json({ error: 'Forbidden' });
    }
    const { rows } = await pool.query(`
      SELECT r.id, r.coupon_code, r.success, r.fail_reason, r.created_at,
             f.name AS farmer_name, f.id AS farmer_id,
             c.input_type, c.quantity
      FROM redemptions r
      JOIN farmers f ON f.id = r.farmer_id
      LEFT JOIN coupons c ON c.code = r.coupon_code
      WHERE r.dealer_id = $1
      ORDER BY r.created_at DESC
      LIMIT 100
    `, [req.params.id]);

    res.json({ history: rows });
  } catch (err) { next(err); }
});

module.exports = router;
