const router = require('express').Router();
const { body, validationResult } = require('express-validator');
const pool   = require('../db/pool');
const { requireAuth, requireRole } = require('../middleware/auth');
const { logAudit } = require('../middleware/audit');

router.use(requireAuth);

// ── GET /api/fraud ────────────────────────────────────────────────────────────
router.get('/', async (req, res, next) => {
  try {
    const { status = 'open', district, priority } = req.query;
    const params = [];
    const conditions = [];

    const effectiveDistrict = req.user.role === 'district_officer' ? req.user.district : district;

    if (status)            { params.push(status);            conditions.push(`status = $${params.length}`); }
    if (effectiveDistrict) { params.push(effectiveDistrict); conditions.push(`district = $${params.length}`); }
    if (priority)          { params.push(priority);          conditions.push(`priority = $${params.length}`); }

    const where = conditions.length ? 'WHERE ' + conditions.join(' AND ') : '';

    const { rows } = await pool.query(
      `SELECT * FROM fraud_alerts ${where} ORDER BY created_at DESC`, params
    );
    res.json({ alerts: rows });
  } catch (err) { next(err); }
});

// ── PATCH /api/fraud/:id/resolve ──────────────────────────────────────────────
router.patch('/:id/resolve',
  requireRole('admin', 'district_officer'),
  async (req, res, next) => {
    try {
      const { rows } = await pool.query(`
        UPDATE fraud_alerts
        SET status='resolved', resolved_by=$1, resolved_at=NOW()
        WHERE id=$2 RETURNING *
      `, [req.user.id, req.params.id]);

      if (!rows[0]) return res.status(404).json({ error: 'Alert not found' });
      await logAudit(req.user.id, req.user.name, 'Fraud Flag Resolved', `Alert ${req.params.id.slice(0,8)}`, 'update');
      res.json({ alert: rows[0] });
    } catch (err) { next(err); }
  }
);

// ── PATCH /api/fraud/:id/investigate ─────────────────────────────────────────
router.patch('/:id/investigate',
  requireRole('admin', 'district_officer'),
  async (req, res, next) => {
    try {
      const { rows } = await pool.query(
        "UPDATE fraud_alerts SET status='investigating' WHERE id=$1 RETURNING *",
        [req.params.id]
      );
      if (!rows[0]) return res.status(404).json({ error: 'Alert not found' });
      res.json({ alert: rows[0] });
    } catch (err) { next(err); }
  }
);

// ── POST /api/fraud ───────────────────────────────────────────────────────────
// Manually create a fraud alert
router.post('/',
  requireRole('admin', 'district_officer'),
  body('title').notEmpty(),
  body('description').notEmpty(),
  body('priority').isIn(['high', 'medium', 'low']),
  body('district').notEmpty(),
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });

    try {
      const { title, description, meta, priority, district, icon } = req.body;
      const { rows } = await pool.query(`
        INSERT INTO fraud_alerts (title, description, meta, priority, district, icon)
        VALUES ($1,$2,$3,$4,$5,$6) RETURNING *
      `, [title, description, meta || null, priority, district, icon || '⚠️']);

      res.status(201).json({ alert: rows[0] });
    } catch (err) { next(err); }
  }
);

module.exports = router;
