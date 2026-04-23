const pool = require('../db/pool');

// Call this after a successful mutation to log it
async function logAudit(userId, userName, action, target, type) {
  try {
    await pool.query(
      'INSERT INTO audit_log (user_id, user_name, action, target, type) VALUES ($1,$2,$3,$4,$5)',
      [userId || null, userName || 'system', action, target, type]
    );
  } catch (err) {
    console.error('Audit log error:', err.message);
  }
}

module.exports = { logAudit };
