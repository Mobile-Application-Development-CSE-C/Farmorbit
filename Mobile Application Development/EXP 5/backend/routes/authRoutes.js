const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const User = require('../models/User');
const { authenticate } = require('../middleware/authMiddleware');

const router = express.Router();
const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

function publicUser(user) {
  return {
    id: user._id,
    fullName: user.fullName,
    email: user.email,
    role: user.role,
    phoneNumber: user.phoneNumber,
    location: user.location,
    createdAt: user.createdAt,
  };
}

router.post('/register', async (req, res, next) => {
  try {
    const { fullName, email, password, role, phoneNumber = '', location = '' } = req.body;
    if (typeof fullName !== 'string' || fullName.trim().length < 2 ||
        typeof email !== 'string' || !emailPattern.test(email.trim()) ||
        typeof password !== 'string' || password.length < 6 ||
        !['farmer', 'owner'].includes(role) ||
        typeof phoneNumber !== 'string' || typeof location !== 'string') {
      return res.status(400).json({ success: false, message: 'Provide a name, valid email, password of at least 6 characters, farmer/owner role, and valid optional contact fields.' });
    }

    const normalizedEmail = email.trim().toLowerCase();
    if (await User.exists({ email: normalizedEmail })) {
      return res.status(409).json({ success: false, message: 'An account with this email already exists.' });
    }
    const user = await User.create({
      fullName: fullName.trim(),
      email: normalizedEmail,
      password: await bcrypt.hash(password, 12),
      role,
      phoneNumber: phoneNumber.trim(),
      location: location.trim(),
    });
    return res.status(201).json({ success: true, message: 'Registration successful.', data: { user: publicUser(user) } });
  } catch (error) {
    if (error.code === 11000) {
      return res.status(409).json({ success: false, message: 'An account with this email already exists.' });
    }
    return next(error);
  }
});

router.post('/login', async (req, res, next) => {
  try {
    const { email, password } = req.body;
    if (typeof email !== 'string' || !emailPattern.test(email.trim()) || typeof password !== 'string') {
      return res.status(400).json({ success: false, message: 'Provide a valid email and password.' });
    }

    const user = await User.findOne({ email: email.trim().toLowerCase() }).select('+password');
    if (!user || !(await bcrypt.compare(password, user.password))) {
      return res.status(401).json({ success: false, message: 'Email or password is incorrect.' });
    }
    const token = jwt.sign(
      { id: user._id.toString(), role: user.role },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN || '7d' },
    );
    return res.json({ success: true, message: 'Login successful.', data: { token, user: publicUser(user) } });
  } catch (error) {
    return next(error);
  }
});

router.get('/me', authenticate, async (req, res, next) => {
  try {
    const user = await User.findById(req.user.id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User account not found.' });
    }
    return res.json({ success: true, data: { user: publicUser(user) } });
  } catch (error) {
    return next(error);
  }
});

router.put('/profile', authenticate, async (req, res, next) => {
  try {
    const updates = {};
    if (Object.prototype.hasOwnProperty.call(req.body, 'fullName')) {
      if (typeof req.body.fullName !== 'string' || req.body.fullName.trim().length < 2 || req.body.fullName.trim().length > 100) {
        return res.status(400).json({ success: false, message: 'Full name must be between 2 and 100 characters.' });
      }
      updates.fullName = req.body.fullName.trim();
    }
    if (Object.prototype.hasOwnProperty.call(req.body, 'phoneNumber')) {
      if (typeof req.body.phoneNumber !== 'string' || req.body.phoneNumber.trim().length > 30) {
        return res.status(400).json({ success: false, message: 'Provide a valid phone number.' });
      }
      updates.phoneNumber = req.body.phoneNumber.trim();
    }
    if (Object.prototype.hasOwnProperty.call(req.body, 'location')) {
      if (typeof req.body.location !== 'string' || req.body.location.trim().length > 120) {
        return res.status(400).json({ success: false, message: 'Provide a valid location.' });
      }
      updates.location = req.body.location.trim();
    }
    if (!Object.keys(updates).length) {
      return res.status(400).json({ success: false, message: 'No editable profile fields were provided.' });
    }
    const user = await User.findByIdAndUpdate(req.user.id, updates, { returnDocument: 'after', runValidators: true });
    if (!user) {
      return res.status(404).json({ success: false, message: 'User account not found.' });
    }
    return res.json({ success: true, message: 'Profile updated.', data: { user: publicUser(user) } });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
