const express = require('express');
const mongoose = require('mongoose');
const Booking = require('../models/Booking');
const Machinery = require('../models/Machinery');
const DeliveryTracking = require('../models/DeliveryTracking');
const { authenticate, allowRoles } = require('../middleware/authMiddleware');
const { createNotification } = require('../utils/notify');
const { isValidCoords } = require('../utils/geo');

const router = express.Router();
const validId = (id) => mongoose.Types.ObjectId.isValid(id);

router.post('/', authenticate, allowRoles('farmer'), async (req, res, next) => {
  try {
    const {
      machineryId,
      startDate,
      endDate,
      operatorRequested = false,
      transportRequested = false,
      notes = '',
      destinationLatitude = null,
      destinationLongitude = null,
    } = req.body;
    const hasDestLat = destinationLatitude !== null && destinationLatitude !== undefined;
    const hasDestLng = destinationLongitude !== null && destinationLongitude !== undefined;
    if (hasDestLat !== hasDestLng || (hasDestLat && !isValidCoords(destinationLatitude, destinationLongitude))) {
      return res.status(400).json({
        success: false,
        message: 'Provide both valid destinationLatitude and destinationLongitude, or omit both.',
      });
    }
    const start = new Date(startDate);
    const end = new Date(endDate);
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    if (!validId(machineryId) || !Number.isFinite(start.getTime()) ||
        !Number.isFinite(end.getTime()) || start < today || start >= end ||
        typeof operatorRequested !== 'boolean' ||
        typeof transportRequested !== 'boolean' ||
        typeof notes !== 'string') {
      return res.status(400).json({ success: false, message: 'Provide valid machinery ID and future dates where the end is after the start.' });
    }

    const machinery = await Machinery.findOne({ _id: machineryId, availability: true });
    if (!machinery) return res.status(404).json({ success: false, message: 'Machinery is not available.' });
    const overlap = await Booking.exists({
      machineryId,
      bookingStatus: { $in: ['pending', 'confirmed'] },
      startDate: { $lt: end },
      endDate: { $gt: start },
    });
    if (overlap) return res.status(409).json({ success: false, message: 'Machinery is already requested or booked for those dates.' });

    const days = Math.max(1, Math.ceil((end.getTime() - start.getTime()) / 86400000));
    const booking = await Booking.create({
      farmerId: req.user.id,
      machineryId,
      startDate: start,
      endDate: end,
      totalCost: days * machinery.pricePerDay,
      operatorRequested,
      transportRequested,
      notes: notes.trim(),
    });
    if (hasDestLat && hasDestLng) {
      const mCoords = machinery.coordinates || {};
      const hasPickup = isValidCoords(mCoords.latitude, mCoords.longitude);
      await DeliveryTracking.findOneAndUpdate(
        { bookingId: booking._id },
        {
          $setOnInsert: {
            bookingId: booking._id,
            ownerId: machinery.ownerId,
            farmerId: req.user.id,
            machineryId: machinery._id,
            pickupLatitude: hasPickup ? mCoords.latitude : null,
            pickupLongitude: hasPickup ? mCoords.longitude : null,
            destinationLatitude,
            destinationLongitude,
            deliveryStatus: 'booking_confirmed',
            statusHistory: [{ status: 'booking_confirmed', updatedAt: new Date(), note: 'Destination recorded with booking request' }],
          },
        },
        { upsert: true, returnDocument: 'after' }
      );
    }
    await booking.populate('farmerId', 'fullName email phoneNumber location');
    await booking.populate('machineryId', 'name category pricePerDay location ownerId coordinates');

    const startLabel = start.toISOString().substring(0, 10);
    const endLabel = end.toISOString().substring(0, 10);
    await createNotification({
      userId: req.user.id,
      title: 'Booking Request Submitted',
      message: `Your booking request for ${machinery.name} (${startLabel} to ${endLabel}) totaling ₹${booking.totalCost.toFixed(0)} has been sent.`,
      type: 'booking_created',
      relatedBookingId: booking._id,
      relatedMachineryId: machinery._id,
    });
    await createNotification({
      userId: machinery.ownerId,
      title: 'New Booking Request',
      message: `${booking.farmerId?.fullName || 'A farmer'} requested ${machinery.name} (${startLabel} to ${endLabel}).`,
      type: 'booking_request',
      relatedBookingId: booking._id,
      relatedMachineryId: machinery._id,
    });

    return res.status(201).json({ success: true, message: 'Booking request created.', data: { booking } });
  } catch (error) {
    return next(error);
  }
});

router.get('/my', authenticate, async (req, res, next) => {
  try {
    let query = {};
    if (req.user.role === 'farmer') {
      query.farmerId = req.user.id;
    } else {
      const ownedMachinery = await Machinery.find({ ownerId: req.user.id }).distinct('_id');
      query.machineryId = { $in: ownedMachinery };
    }
    const bookings = await Booking.find(query)
      .populate('farmerId', 'fullName email phoneNumber location')
      .populate('machineryId', 'name category pricePerDay location ownerId coordinates')
      .sort({ createdAt: -1 });
    return res.json({ success: true, data: { bookings } });
  } catch (error) {
    return next(error);
  }
});

router.patch('/:id/status', authenticate, async (req, res, next) => {
  try {
    const { status, conditionStatus = '', returnNotes = '' } = req.body;
    const validConditions = ['', 'good', 'minor_wear', 'needs_repair'];
    if (!validId(req.params.id) ||
        !['confirmed', 'rejected', 'completed', 'cancelled'].includes(status) ||
        typeof conditionStatus !== 'string' || !validConditions.includes(conditionStatus) ||
        typeof returnNotes !== 'string') {
      return res.status(400).json({ success: false, message: 'Provide a valid booking ID and status (confirmed, rejected, completed, or cancelled).' });
    }

    const booking = await Booking.findById(req.params.id)
      .populate('machineryId', 'name category pricePerDay location ownerId')
      .populate('farmerId', 'fullName email phoneNumber location');
    if (!booking || !booking.machineryId) {
      return res.status(404).json({ success: false, message: 'Booking not found.' });
    }

    if (status === 'cancelled') {
      if (req.user.role !== 'farmer' || booking.farmerId?._id?.toString() !== req.user.id) {
        return res.status(403).json({ success: false, message: 'You do not have permission for this operation.' });
      }
      if (booking.bookingStatus !== 'pending') {
        return res.status(409).json({ success: false, message: 'Only pending bookings can be cancelled.' });
      }
      booking.bookingStatus = 'cancelled';
      await booking.save();

      await createNotification({
        userId: req.user.id,
        title: 'Booking Cancelled',
        message: `Your booking request for ${booking.machineryId.name} has been cancelled.`,
        type: 'booking_cancelled',
        relatedBookingId: booking._id,
        relatedMachineryId: booking.machineryId._id,
      });
      await createNotification({
        userId: booking.machineryId.ownerId,
        title: 'Booking Cancelled by Farmer',
        message: `${booking.farmerId?.fullName || 'A farmer'} cancelled the request for ${booking.machineryId.name}.`,
        type: 'booking_cancelled',
        relatedBookingId: booking._id,
        relatedMachineryId: booking.machineryId._id,
      });

      return res.json({ success: true, message: 'Booking cancelled.', data: { booking } });
    }

    if (req.user.role !== 'owner') {
      return res.status(403).json({ success: false, message: 'You do not have permission for this operation.' });
    }
    if (booking.machineryId.ownerId.toString() !== req.user.id) {
      return res.status(404).json({ success: false, message: 'Booking not found for this owner.' });
    }

    if (status === 'confirmed' || status === 'rejected') {
      if (booking.bookingStatus !== 'pending') {
        return res.status(409).json({ success: false, message: 'Only pending bookings can be updated.' });
      }
      if (status === 'confirmed') {
        const overlap = await Booking.exists({
          _id: { $ne: booking._id },
          machineryId: booking.machineryId._id,
          bookingStatus: 'confirmed',
          startDate: { $lt: booking.endDate },
          endDate: { $gt: booking.startDate },
        });
        if (overlap) return res.status(409).json({ success: false, message: 'Another confirmed booking overlaps these dates.' });
      }
      booking.bookingStatus = status;
    } else if (status === 'completed') {
      if (booking.bookingStatus !== 'confirmed') {
        return res.status(409).json({ success: false, message: 'Only confirmed bookings can be marked as returned/completed.' });
      }
      booking.bookingStatus = 'completed';
      booking.conditionStatus = conditionStatus;
      booking.returnNotes = returnNotes.trim();
      booking.returnedAt = new Date();
    }

    await booking.save();

    if (status === 'confirmed') {
      await createNotification({
        userId: booking.farmerId._id,
        title: 'Booking Confirmed',
        message: `Great news! Your booking for ${booking.machineryId.name} has been confirmed by the owner.`,
        type: 'booking_confirmed',
        relatedBookingId: booking._id,
        relatedMachineryId: booking.machineryId._id,
      });
    } else if (status === 'rejected') {
      await createNotification({
        userId: booking.farmerId._id,
        title: 'Booking Rejected',
        message: `Your booking request for ${booking.machineryId.name} was declined by the owner.`,
        type: 'booking_rejected',
        relatedBookingId: booking._id,
        relatedMachineryId: booking.machineryId._id,
      });
    } else if (status === 'completed') {
      const condText = conditionStatus
        ? ` Condition logged: ${conditionStatus.replace('_', ' ')}.`
        : '';
      await createNotification({
        userId: booking.farmerId._id,
        title: 'Rental Completed',
        message: `Your rental for ${booking.machineryId.name} has been marked completed.${condText}`,
        type: 'booking_completed',
        relatedBookingId: booking._id,
        relatedMachineryId: booking.machineryId._id,
      });
    }

    return res.json({ success: true, message: `Booking ${status}.`, data: { booking } });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
