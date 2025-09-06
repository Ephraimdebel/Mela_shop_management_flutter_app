const conn = require("../config/db.config");
const bcrypt = require("bcrypt")
const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET; // use env variable
const JWT_EXPIRES_IN = '7d';

async function signUp({ username, email, password, role }) {
  const userRole = role || 'seller';

  const existing = await conn.query('SELECT * FROM users WHERE email=?', [email]);
  if (existing.length > 0) throw new Error('Email already exists');

  const hashedPassword = await bcrypt.hash(password, 10);

  const result = await conn.query(
    `INSERT INTO users (username, email, password_hash, role, is_paid, created_at)
     VALUES (?, ?, ?, ?, false, NOW())`,
    [username, email, hashedPassword, userRole]
  );
// singup also should return the toke as the login 

  const token = jwt.sign({ userId: result.insertId, role: userRole }, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });
  return {
    token,
    user: {
      id: result.insertId,
      username,
      email,
      role: userRole,
      isPaid: false,
    },
  };
}

async function signIn({ email, password }) {
  // console.log("email ")
  const rows = await conn.query('SELECT * FROM users WHERE email=?', [email]);
  if (rows.length === 0) throw new Error('Invalid-credentials');
// console.log("rows ", rows)
  const user = rows[0];
  const match = await bcrypt.compare(password, user.password_hash);
  if (!match) throw new Error('Invalid-credentials');

  const token = jwt.sign({ userId: user.id, role: user.role }, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });

  return {
    token,
    user: {
      id: user.id,
      username: user.username,
      email: user.email,
      role: user.role,
      isPaid: !!user.is_paid,
    },
  };
}

async function getSignedInUser(userId) {
  const rows = await conn.query('SELECT id, username, email, role, is_paid FROM users WHERE id=?', [userId]);
  if (rows.length === 0) throw new Error('User not found');
  return rows[0];
}

function verifyToken(token) {
  return jwt.verify(token, JWT_SECRET);
}

module.exports = { signUp, signIn, getSignedInUser, verifyToken };
