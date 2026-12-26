const express = require('express');
const mongoose = require('mongoose');
const Booking = require('../models/Booking');
const Machinery = require('../models/Machinery');
const { authenticate, allowRoles } = require('../middleware/authMiddleware');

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
    } = req.body;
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
    await booking.populate('farmerId', 'fullName email phoneNumber location');
    await booking.populate('machineryId', 'name category pricePerDay location ownerId');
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
      .populate('machineryId', 'name category pricePerDay location ownerId')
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
    return res.json({ success: true, message: `Booking ${status}.`, data: { booking } });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
