const router = require('express').Router();
const pool   = require('../db/pool');
const { requireAuth, requireRole } = require('../middleware/auth');

router.use(requireAuth, requireRole('admin', 'district_officer'));

// ── GET /api/analytics/dashboard ─────────────────────────────────────────────
router.get('/dashboard', async (req, res, next) => {
  try {
    const [farmers, coupons, fraud, stock] = await Promise.all([
      pool.query(`
        SELECT
          COUNT(*)                                        AS total,
          COUNT(*) FILTER (WHERE status='verified')      AS verified,
          COUNT(*) FILTER (WHERE status='pending')       AS pending,
          COUNT(*) FILTER (WHERE status='flagged')       AS flagged,
          COUNT(*) FILTER (WHERE created_at > NOW()-INTERVAL '30 days') AS this_month
        FROM farmers
      `),
      pool.query(`
        SELECT
          COUNT(*)                                        AS total_issued,
          COUNT(*) FILTER (WHERE status='redeemed')      AS redeemed,
          COUNT(*) FILTER (WHERE status='blocked')       AS blocked,
          ROUND(COUNT(*) FILTER (WHERE status='redeemed')::NUMERIC / NULLIF(COUNT(*),0) * 100, 1) AS redemption_rate
        FROM coupons
      `),
      pool.query(`
        SELECT
          COUNT(*)                                        AS total,
          COUNT(*) FILTER (WHERE status='open')          AS open,
          COUNT(*) FILTER (WHERE status='resolved')      AS resolved,
          COUNT(*) FILTER (WHERE created_at > NOW()-INTERVAL '1 day') AS today
        FROM fraud_alerts
      `),
      pool.query(`
        SELECT SUM(available) AS total_available, SUM(total) AS total_capacity
        FROM stock WHERE unit = 't'
      `),
    ]);

    res.json({
      farmers:  farmers.rows[0],
      coupons:  coupons.rows[0],
      fraud:    fraud.rows[0],
      stock:    stock.rows[0],
    });
  } catch (err) { next(err); }
});

// ── GET /api/analytics/districts ─────────────────────────────────────────────
router.get('/districts', async (req, res, next) => {
  try {
    const { rows } = await pool.query(`
      SELECT
        f.district,
        COUNT(f.id)                                          AS farmers,
        COUNT(c.code) FILTER (WHERE c.status='redeemed')    AS redeemed,
        COUNT(c.code)                                        AS issued,
        ROUND(COUNT(c.code) FILTER (WHERE c.status='redeemed')::NUMERIC / NULLIF(COUNT(c.code),0) * 100, 1) AS redemption_pct
      FROM farmers f
      LEFT JOIN coupons c ON c.farmer_id = f.id
      GROUP BY f.district
      ORDER BY farmers DESC
    `);
    res.json({ districts: rows });
  } catch (err) { next(err); }
});

// ── GET /api/analytics/registrations-over-time ───────────────────────────────
router.get('/registrations-over-time', async (req, res, next) => {
  try {
    const { rows } = await pool.query(`
      SELECT
        DATE_TRUNC('month', created_at) AS month,
        COUNT(*) AS count
      FROM farmers
      WHERE created_at > NOW() - INTERVAL '6 months'
      GROUP BY month
      ORDER BY month
    `);
    res.json({ data: rows });
  } catch (err) { next(err); }
});

module.exports = router;
