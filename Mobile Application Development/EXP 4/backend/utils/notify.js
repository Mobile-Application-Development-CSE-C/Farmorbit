const Notification = require('../models/Notification');

async function createNotification({
  userId,
  title,
  message,
  type = 'general',
  relatedBookingId = null,
  relatedMachineryId = null,
}) {
  try {
    if (!userId || !title || !message) return null;
    return await Notification.create({
      userId,
      title: String(title).trim().slice(0, 120),
      message: String(message).trim().slice(0, 500),
      type,
      relatedBookingId,
      relatedMachineryId,
      isRead: false,
    });
  } catch (error) {
    console.error('Notification creation failed:', error.message);
    return null;
  }
}

module.exports = { createNotification };
