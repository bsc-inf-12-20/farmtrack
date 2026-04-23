const router = require('express').Router();
const pool   = require('../db/pool');
const { requireAuth } = require('../middleware/auth');

router.use(requireAuth);

// ── GET /api/villages?district=Zomba ─────────────────────────────────────────
// Aggregate village-level stats from farmers table
router.get('/', async (req, res, next) => {
  try {
    const district = req.user.role === 'district_officer' ? req.user.district : req.query.district;
    if (!district) return res.status(400).json({ error: 'district is required' });

    const { rows } = await pool.query(`
      SELECT
        f.village                                           AS name,
        f.ta,
        COUNT(f.id)                                         AS registered,
        COUNT(f.id) FILTER (WHERE f.status='verified')     AS verified,
        COUNT(c.code) FILTER (WHERE c.status='redeemed')   AS coupons_redeemed,
        COUNT(c.code)                                       AS coupons_issued
      FROM farmers f
      LEFT JOIN coupons c ON c.farmer_id = f.id
      WHERE f.district = $1
      GROUP BY f.village, f.ta
      ORDER BY registered DESC
    `, [district]);

    res.json({ villages: rows });
  } catch (err) { next(err); }
});

module.exports = router;
