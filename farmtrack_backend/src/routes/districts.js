const router = require('express').Router();
const pool   = require('../db/pool');
const { requireAuth } = require('../middleware/auth');

router.use(requireAuth);

// ── GET /api/districts ────────────────────────────────────────────────────────
// Summary of all districts with stats
router.get('/', async (req, res, next) => {
  try {
    const { rows } = await pool.query(`
      SELECT
        f.district,
        COUNT(f.id)                                          AS farmers,
        COUNT(f.id) FILTER (WHERE f.status = 'verified')    AS verified,
        COUNT(f.id) FILTER (WHERE f.status = 'pending')     AS pending,
        COUNT(f.id) FILTER (WHERE f.status = 'flagged')     AS flagged,
        COUNT(c.code)                                        AS coupons_issued,
        COUNT(c.code) FILTER (WHERE c.status = 'redeemed')  AS coupons_redeemed,
        u.name                                               AS officer_name,
        u.email                                              AS officer_email
      FROM farmers f
      LEFT JOIN coupons c ON c.farmer_id = f.id
      LEFT JOIN users u ON u.district = f.district AND u.role = 'district_officer'
      GROUP BY f.district, u.name, u.email
      ORDER BY f.district
    `);

    res.json({ districts: rows });
  } catch (err) { next(err); }
});

// ── GET /api/districts/:name ──────────────────────────────────────────────────
router.get('/:name', async (req, res, next) => {
  try {
    const district = req.params.name;

    // Farmers in this district
    const { rows: farmers } = await pool.query(`
      SELECT id, name, village, nid, status, phone, farm_size_ha, created_at
      FROM farmers WHERE district = $1 ORDER BY created_at DESC
    `, [district]);

    // Coupon stats
    const { rows: couponStats } = await pool.query(`
      SELECT status, COUNT(*) AS count
      FROM coupons WHERE district = $1
      GROUP BY status
    `, [district]);

    // Stock in this district
    const { rows: stock } = await pool.query(`
      SELECT warehouse, input_type, unit, available, allocated, total
      FROM stock WHERE district = $1
    `, [district]);

    // Fraud alerts
    const { rows: alerts } = await pool.query(`
      SELECT id, title, description, priority, status, created_at
      FROM fraud_alerts WHERE district = $1 AND status = 'open'
      ORDER BY created_at DESC
    `, [district]);

    // Officer
    const { rows: officers } = await pool.query(
      "SELECT id, name, email FROM users WHERE district=$1 AND role='district_officer'",
      [district]
    );

    res.json({ district, farmers, coupon_stats: couponStats, stock, alerts, officer: officers[0] || null });
  } catch (err) { next(err); }
});

module.exports = router;
