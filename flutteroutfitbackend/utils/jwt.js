const jwt = require('jsonwebtoken');

const getSecret = () => process.env.JWT_SECRET || 'looma_dev_jwt_secret_key_2026';

const generateToken = (userId) => {
  return jwt.sign({ id: userId }, getSecret(), {
    expiresIn: process.env.JWT_EXPIRES_IN || '7d',
  });
};

module.exports = { generateToken };
