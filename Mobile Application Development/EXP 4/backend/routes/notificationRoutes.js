const express = require('express');
const mongoose = require('mongoose');
const Notification = require('../models/Notification');
const { authenticate } = require('../middleware/authMiddleware');

const router = express.Router();
const validId = (id) => mongoose.Types.ObjectId.isValid(id);

// Get all notifications for the logged-in user (newest first)
router.get('/', authenticate, async (req, res, next) => {
  try {
    const notifications = await Notification.find({ userId: req.user.id })
      .sort({ createdAt: -1 })
      .limit(100);
    const unreadCount = await Notification.countDocuments({
      userId: req.user.id,
      isRead: false,
    });
    return res.json({
      success: true,
      data: { notifications, unreadCount },
    });
  } catch (error) {
    return next(error);
  }
});

// Mark all unread notifications for the logged-in user as read
router.patch('/read-all', authenticate, async (req, res, next) => {
  try {
    const result = await Notification.updateMany(
      { userId: req.user.id, isRead: false },
      { $set: { isRead: true } }
    );
    return res.json({
      success: true,
      message: 'All notifications marked as read.',
      data: {
        updatedCount: result.modifiedCount || 0,
        unreadCount: 0,
      },
    });
  } catch (error) {
    return next(error);
  }
});

// Mark a single notification as read (owner-scoped)
router.patch('/:id/read', authenticate, async (req, res, next) => {
  try {
    if (!validId(req.params.id)) {
      return res.status(400).json({ success: false, message: 'Invalid notification ID.' });
    }
    const notification = await Notification.findOneAndUpdate(
      { _id: req.params.id, userId: req.user.id },
      { $set: { isRead: true } },
      { returnDocument: 'after' }
    );
    if (!notification) {
      return res.status(404).json({ success: false, message: 'Notification not found.' });
    }
    const unreadCount = await Notification.countDocuments({
      userId: req.user.id,
      isRead: false,
    });
    return res.json({
      success: true,
      message: 'Notification marked as read.',
      data: { notification, unreadCount },
    });
  } catch (error) {
    return next(error);
  }
});

// Delete a single notification (owner-scoped)
router.delete('/:id', authenticate, async (req, res, next) => {
  try {
    if (!validId(req.params.id)) {
      return res.status(400).json({ success: false, message: 'Invalid notification ID.' });
    }
    const deleted = await Notification.findOneAndDelete({
      _id: req.params.id,
      userId: req.user.id,
    });
    if (!deleted) {
      return res.status(404).json({ success: false, message: 'Notification not found.' });
    }
    const unreadCount = await Notification.countDocuments({
      userId: req.user.id,
      isRead: false,
    });
    return res.json({
      success: true,
      message: 'Notification deleted.',
      data: { unreadCount },
    });
  } catch (error) {
    return next(error);
  }
});

// Clear read notifications (or all when ?all=true) for the logged-in user
router.delete('/', authenticate, async (req, res, next) => {
  try {
    const clearAll = String(req.query.all || '').toLowerCase() === 'true';
    const filter = clearAll
      ? { userId: req.user.id }
      : { userId: req.user.id, isRead: true };
    const result = await Notification.deleteMany(filter);
    const unreadCount = await Notification.countDocuments({
      userId: req.user.id,
      isRead: false,
    });
    return res.json({
      success: true,
      message: clearAll
        ? 'All notifications cleared.'
        : 'Read notifications cleared.',
      data: {
        deletedCount: result.deletedCount || 0,
        unreadCount,
      },
    });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
