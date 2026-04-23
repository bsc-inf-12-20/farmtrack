require('dotenv').config();
const express = require('express');
const helmet  = require('helmet');
const cors    = require('cors');
const rateLimit = require('express-rate-limit');

const authRoutes       = require('./src/routes/auth');
const farmerRoutes     = require('./src/routes/farmers');
const couponRoutes     = require('./src/routes/coupons');
const dealerRoutes     = require('./src/routes/dealers');
const districtRoutes   = require('./src/routes/districts');
const stockRoutes      = require('./src/routes/stock');
const fraudRoutes      = require('./src/routes/fraud');
const auditRoutes      = require('./src/routes/audit');
const analyticsRoutes  = require('./src/routes/analytics');
const villageRoutes    = require('./src/routes/villages');
const { errorHandler } = require('./src/middleware/error');

const app = express();

// ── Security ──────────────────────────────────────────────────────────────────
app.use(helmet());
app.use(cors({ origin: '*' })); // tighten in production
app.use(express.json());

// ── Rate limiting ─────────────────────────────────────────────────────────────
const limiter = rateLimit({ windowMs: 15 * 60 * 1000, max: 200 });
const authLimiter = rateLimit({ windowMs: 15 * 60 * 1000, max: 20 });
app.use(limiter);

// ── Routes ────────────────────────────────────────────────────────────────────
app.use('/api/auth',      authLimiter, authRoutes);
app.use('/api/farmers',   farmerRoutes);
app.use('/api/coupons',   couponRoutes);
app.use('/api/dealers',   dealerRoutes);
app.use('/api/districts', districtRoutes);
app.use('/api/stock',     stockRoutes);
app.use('/api/fraud',     fraudRoutes);
app.use('/api/audit',     auditRoutes);
app.use('/api/analytics', analyticsRoutes);
app.use('/api/villages',  villageRoutes);

// ── Health check ──────────────────────────────────────────────────────────────
app.get('/health', (_, res) => res.json({ status: 'ok', version: '1.0.0' }));

// ── Error handler ─────────────────────────────────────────────────────────────
app.use(errorHandler);

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`FarmTrack API running on port ${PORT}`));
