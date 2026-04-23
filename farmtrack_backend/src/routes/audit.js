const router = require('express').Router();
const pool   = require('../db/pool');
const { requireAuth, requireRole } = require('../middleware/auth');

router.use(requireAuth, requireRole('admin', 'district_officer'));

// ── GET /api/audit ────────────────────────────────────────────────────────────
router.get('/', async (req, res, next) => {
  try {
    const { type, limit = 100, offset = 0 } = req.query;
    const params = [];
    let where = '';
    if (type) { params.push(type); where = 'WHERE type = $1'; }
    params.push(Number(limit), Number(offset));

    const { rows } = await pool.query(`
      SELECT * FROM audit_log ${where}
      ORDER BY created_at DESC
      LIMIT $${params.length - 1} OFFSET $${params.length}
    `, params);

    res.json({ entries: rows });
  } catch (err) { next(err); }
});

module.exports = router;
