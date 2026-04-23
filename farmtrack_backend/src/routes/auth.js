const router  = require('express').Router();
const bcrypt  = require('bcryptjs');
const jwt     = require('jsonwebtoken');
const { body, validationResult } = require('express-validator');
const pool    = require('../db/pool');
const { requireAuth } = require('../middleware/auth');

function sign(payload) {
  return jwt.sign(payload, process.env.JWT_SECRET, { expiresIn: process.env.JWT_EXPIRES_IN || '7d' });
}

// ── POST /api/auth/admin/login ────────────────────────────────────────────────
// Used by Admin portal and District Officer app
router.post('/admin/login',
  body('email').isEmail(),
  body('password').notEmpty(),
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });

    try {
      const { email, password } = req.body;
      const { rows } = await pool.query(
        'SELECT * FROM users WHERE email = $1 AND active = TRUE', [email]
      );
      const user = rows[0];
      if (!user || !(await bcrypt.compare(password, user.password))) {
        return res.status(401).json({ error: 'Invalid credentials' });
      }
      const token = sign({ id: user.id, email: user.email, role: user.role, district: user.district, name: user.name });
      res.json({ token, user: { id: user.id, name: user.name, email: user.email, role: user.role, district: user.district } });
    } catch (err) { next(err); }
  }
);

// ── POST /api/auth/dealer/login ───────────────────────────────────────────────
router.post('/dealer/login',
  body('dealer_id').notEmpty(),
  body('pin').isLength({ min: 6, max: 6 }),
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });

    try {
      const { dealer_id, pin } = req.body;
      const { rows } = await pool.query(
        'SELECT * FROM dealers WHERE id = $1 AND status != $2', [dealer_id, 'suspended']
      );
      const dealer = rows[0];
      if (!dealer || !(await bcrypt.compare(pin, dealer.pin_hash))) {
        return res.status(401).json({ error: 'Invalid dealer ID or PIN' });
      }
      const token = sign({ id: dealer.id, role: 'dealer', name: dealer.name, district: dealer.district });
      res.json({
        token,
        dealer: {
          id: dealer.id, name: dealer.name, district: dealer.district,
          location: dealer.location, phone: dealer.phone,
          quota: dealer.quota, status: dealer.status,
        },
      });
    } catch (err) { next(err); }
  }
);

// ── POST /api/auth/farmer/request-otp ────────────────────────────────────────
router.post('/farmer/request-otp',
  body('phone').notEmpty(),
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });

    try {
      const { phone } = req.body;
      const code = Math.floor(100000 + Math.random() * 900000).toString();
      const expiresAt = new Date(Date.now() + 5 * 60 * 1000); // 5 min

      await pool.query(`
        INSERT INTO otps (phone, code, expires_at, attempts)
        VALUES ($1, $2, $3, 0)
        ON CONFLICT (phone) DO UPDATE SET code=$2, expires_at=$3, attempts=0
      `, [phone, code, expiresAt]);

      // In production: send via Africa's Talking SMS
      // For now, return code in dev mode only
      const response = { message: 'OTP sent' };
      if (process.env.NODE_ENV !== 'production') response.dev_otp = code;
      res.json(response);
    } catch (err) { next(err); }
  }
);

// ── POST /api/auth/farmer/verify-otp ─────────────────────────────────────────
router.post('/farmer/verify-otp',
  body('phone').notEmpty(),
  body('code').isLength({ min: 6, max: 6 }),
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });

    try {
      const { phone, code } = req.body;
      const { rows } = await pool.query(
        'SELECT * FROM otps WHERE phone = $1', [phone]
      );
      const otp = rows[0];

      if (!otp || otp.code !== code || new Date(otp.expires_at) < new Date()) {
        return res.status(401).json({ error: 'Invalid or expired OTP' });
      }

      // Delete used OTP
      await pool.query('DELETE FROM otps WHERE phone = $1', [phone]);

      // Find or create farmer record
      const farmerRes = await pool.query('SELECT * FROM farmers WHERE phone = $1', [phone]);
      const farmer = farmerRes.rows[0];

      if (!farmer) {
        // New user — return partial token, farmer must complete registration
        const token = sign({ phone, role: 'farmer_unregistered' });
        return res.json({ token, registered: false });
      }

      const token = sign({ id: farmer.id, phone: farmer.phone, role: 'farmer', name: farmer.name });
      res.json({ token, registered: true, farmer: _farmerPublic(farmer) });
    } catch (err) { next(err); }
  }
);

// ── GET /api/auth/me ──────────────────────────────────────────────────────────
router.get('/me', requireAuth, async (req, res, next) => {
  try {
    if (req.user.role === 'farmer') {
      const { rows } = await pool.query('SELECT * FROM farmers WHERE id = $1', [req.user.id]);
      return res.json({ user: req.user, farmer: rows[0] ? _farmerPublic(rows[0]) : null });
    }
    if (req.user.role === 'dealer') {
      const { rows } = await pool.query('SELECT id,name,district,location,phone,quota,status FROM dealers WHERE id=$1', [req.user.id]);
      return res.json({ user: req.user, dealer: rows[0] || null });
    }
    const { rows } = await pool.query('SELECT id,name,email,role,district FROM users WHERE id=$1', [req.user.id]);
    res.json({ user: rows[0] || req.user });
  } catch (err) { next(err); }
});

function _farmerPublic(f) {
  return {
    id: f.id, name: f.name, district: f.district, village: f.village,
    phone: f.phone, status: f.status, farm_size_ha: f.farm_size_ha,
    season: f.season, primary_crop: f.primary_crop,
  };
}

module.exports = router;
