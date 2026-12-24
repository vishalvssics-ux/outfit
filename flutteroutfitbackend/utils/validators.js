const EMAIL_REGEX = /^[^@]+@[^@]+\.[^@]+$/;

const isValidEmail = (email) => EMAIL_REGEX.test(String(email || '').trim());

// Matches RegisterPage: 8+ characters and at least one number
const isValidRegistrationPassword = (password) => {
  if (typeof password !== 'string') return false;
  return password.length >= 8 && /\d/.test(password);
};

// Matches NewPasswordPage: 8+ characters, at least one uppercase letter and one number
const isStrongPassword = (password) => {
  if (typeof password !== 'string') return false;
  return password.length >= 8 && /[A-Z]/.test(password) && /[0-9]/.test(password);
};

const generateOtpCode = () => {
  return String(Math.floor(100000 + Math.random() * 900000));
};

const normalizeUsername = (raw, fallbackPrefix = 'user') => {
  const cleaned = String(raw || '')
    .trim()
    .replace(/^@+/, '')
    .toLowerCase()
    .replace(/[^a-z0-9._]/g, '');

  const base = cleaned || `${fallbackPrefix}${Math.floor(1000 + Math.random() * 9000)}`;
  return `@${base}`;
};

module.exports = {
  isValidEmail,
  isValidRegistrationPassword,
  isStrongPassword,
  generateOtpCode,
  normalizeUsername,
};
