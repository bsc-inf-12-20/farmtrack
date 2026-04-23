const router = require('express').Router();
const { body, validationResult } = require('express-validator');
const pool   = require('../db/pool');
const { requireAuth, requireRole } = require('../middleware/auth');
const { logAudit } = require('../middleware/audit');

router.use(requireAuth);

// ── GET /api/stock ────────────────────────────────────────────────────────────
router.get('/', async (req, res, next) => {
  try {
    const { district } = req.query;
    const effectiveDistrict = req.user.role === 'district_officer' ? req.user.district : district;

    const params = [];
    let where = '';
    if (effectiveDistrict) { params.push(effectiveDistrict); where = 'WHERE district = $1'; }

    const { rows } = await pool.query(
      `SELECT * FROM stock ${where} ORDER BY district, input_type`, params
    );
    res.json({ stock: rows });
  } catch (err) { next(err); }
});

// ── PATCH /api/stock/:id ──────────────────────────────────────────────────────
router.patch('/:id',
  requireRole('admin'),
  body('available').optional().isInt({ min: 0 }),
  body('allocated').optional().isInt({ min: 0 }),
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });

    try {
      const updates = [];
      const params = [];
      if (req.body.available !== undefined) { params.push(req.body.available); updates.push(`available=$${params.length}`); }
      if (req.body.allocated !== undefined) { params.push(req.body.allocated); updates.push(`allocated=$${params.length}`); }
      if (!updates.length) return res.status(400).json({ error: 'Nothing to update' });

      params.push(req.params.id);
      updates.push('updated_at=NOW()');

      const { rows } = await pool.query(
        `UPDATE stock SET ${updates.join(',')} WHERE id=$${params.length} RETURNING *`, params
      );
      if (!rows[0]) return res.status(404).json({ error: 'Stock item not found' });
      await logAudit(req.user.id, req.user.name, 'Stock Level Adjusted', rows[0].warehouse, 'update');
      res.json({ stock: rows[0] });
    } catch (err) { next(err); }
  }
);

module.exports = router;
