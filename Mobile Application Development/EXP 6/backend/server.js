
require('dotenv').config();

const express = require('express');
const cors = require('cors');
const mongoose = require('mongoose');
const connectDatabase = require('./config/db');

const app = express();

// Middleware
app.use(cors());
app.use(express.json({ limit: '1mb' }));

// Validate JSON request body
app.use((req, res, next) => {
  if (
    ['POST', 'PUT', 'PATCH'].includes(req.method) &&
    (!req.body || typeof req.body !== 'object' || Array.isArray(req.body))
  ) {
    return res.status(400).json({
      success: false,
      message: 'A JSON object body is required.',
    });
  }

  next();
});

// Health check
app.get('/api/health', (req, res) => {
  const connected = mongoose.connection.readyState === 1;

  res.status(connected ? 200 : 503).json({
    success: connected,
    status: connected ? 'ok' : 'database_disconnected',
    database: connected ? mongoose.connection.name : 'disconnected',
  });
});

// API routes
app.use('/api/auth', require('./routes/authRoutes'));
app.use('/api/machinery', require('./routes/machineryRoutes'));
app.use('/api/bookings', require('./routes/bookingRoutes'));
app.use('/api/notifications', require('./routes/notificationRoutes'));
app.use('/api/tracking', require('./routes/trackingRoutes'));

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'API route not found.',
  });
});

// Error handler
app.use((error, req, res, next) => {
  if (
    error instanceof SyntaxError &&
    Object.prototype.hasOwnProperty.call(error, 'body')
  ) {
    return res.status(400).json({
      success: false,
      message: 'Request body contains invalid JSON.',
    });
  }

  if (
    error.name === 'ValidationError' ||
    error.name === 'CastError'
  ) {
    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }

  console.error('Server error:', error);

  return res.status(500).json({
    success: false,
    message: 'An unexpected server error occurred.',
  });
});

// Server configuration
const port = Number(process.env.PORT) || 5001;

// Start server
async function start() {
  if (!process.env.JWT_SECRET) {
    throw new Error(
      'JWT_SECRET is not configured. Check your backend/.env file.'
    );
  }

  if (!process.env.MONGODB_URI) {
    throw new Error(
      'MONGODB_URI is not configured. Check your backend/.env file.'
    );
  }

  // Connect to MongoDB before starting the API server
  await connectDatabase();

  app.listen(port, '0.0.0.0', () => {
    console.log(`FarmOrbit API listening on port ${port}`);
    console.log('MongoDB database connection established.');
  });
}

// Run server
if (require.main === module) {
  start().catch((error) => {
    console.error('Backend startup failed:', error.message);
    process.exitCode = 1;
  });
}

module.exports = app;
