const path = require('path');
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');

const apiRoutes = require('./routes');
const { notFound, errorHandler } = require('./middleware/errorHandler');

const app = express();

// Security & logging middleware
app.use(helmet({ crossOriginResourcePolicy: { policy: 'cross-origin' } }));
app.use(cors());
app.use(morgan(process.env.NODE_ENV === 'production' ? 'combined' : 'dev'));

// Body parsers
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// Static uploaded images
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Root welcome route
app.get('/', (_req, res) => {
  res.status(200).json({
    success: true,
    message: 'Welcome to the Looma (flutter_outfit) Backend API',
    health: '/api/health',
  });
});

// Mount API routes
app.use('/api', apiRoutes);

// 404 & centralized error handler
app.use(notFound);
app.use(errorHandler);

module.exports = app;
