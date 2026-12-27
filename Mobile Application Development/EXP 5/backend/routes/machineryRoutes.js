const express = require('express');
const mongoose = require('mongoose');
const Machinery = require('../models/Machinery');
const Booking = require('../models/Booking');
const { authenticate, allowRoles } = require('../middleware/authMiddleware');
const { createNotification } = require('../utils/notify');

const router = express.Router();
const validId = (id) => mongoose.Types.ObjectId.isValid(id);

router.get('/', async (req, res, next) => {
  try {
    const filter = { availability: true };
    if (req.query.category && String(req.query.category).trim().toLowerCase() !== 'all') {
      filter.category = new RegExp(`^${String(req.query.category).trim().replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}$`, 'i');
    }
    if (req.query.search && String(req.query.search).trim()) {
      const search = String(req.query.search).trim().replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
      filter.$or = [{ name: new RegExp(search, 'i') }, { description: new RegExp(search, 'i') }, { location: new RegExp(search, 'i') }];
    }
    const machinery = await Machinery.find(filter).populate('ownerId', 'fullName location').sort({ createdAt: -1 });
    return res.json({ success: true, data: { machinery } });
  } catch (error) {
    return next(error);
  }
});

router.get('/my', authenticate, allowRoles('owner'), async (req, res, next) => {
  try {
    const machinery = await Machinery.find({ ownerId: req.user.id }).sort({ createdAt: -1 });
    return res.json({ success: true, data: { machinery } });
  } catch (error) {
    return next(error);
  }
});

router.post('/', authenticate, allowRoles('owner'), async (req, res, next) => {
  try {
    const {
      name,
      category,
      description = '',
      pricePerDay,
      location,
      availability = true,
      maintenanceStatus = 'operational',
      serviceNotes = '',
    } = req.body;
    const validMaintenance = ['operational', 'maintenance_due', 'under_repair'];
    if (typeof name !== 'string' || name.trim().length < 2 ||
        typeof category !== 'string' || !category.trim() ||
        typeof description !== 'string' ||
        typeof pricePerDay !== 'number' || !Number.isFinite(pricePerDay) || pricePerDay < 0 ||
        typeof location !== 'string' || !location.trim() ||
        typeof availability !== 'boolean' ||
        !validMaintenance.includes(maintenanceStatus) ||
        typeof serviceNotes !== 'string') {
      return res.status(400).json({ success: false, message: 'Provide name, category, non-negative daily price, location, and valid availability.' });
    }
    const machinery = await Machinery.create({
      name: name.trim(),
      category: category.trim(),
      description: description.trim(),
      pricePerDay,
      location: location.trim(),
      availability,
      maintenanceStatus,
      serviceNotes: serviceNotes.trim(),
      ownerId: req.user.id,
    });
    await machinery.populate('ownerId', 'fullName location');
    return res.status(201).json({ success: true, message: 'Machinery added.', data: { machinery } });
  } catch (error) {
    return next(error);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    if (!validId(req.params.id)) return res.status(400).json({ success: false, message: 'Invalid machinery ID.' });
    const machinery = await Machinery.findById(req.params.id).populate('ownerId', 'fullName location');
    if (!machinery) return res.status(404).json({ success: false, message: 'Machinery not found.' });
    return res.json({ success: true, data: { machinery } });
  } catch (error) {
    return next(error);
  }
});

router.put('/:id', authenticate, allowRoles('owner'), async (req, res, next) => {
  try {
    if (!validId(req.params.id)) return res.status(400).json({ success: false, message: 'Invalid machinery ID.' });
    const updates = {};
    const validMaintenance = ['operational', 'maintenance_due', 'under_repair'];
    if (Object.prototype.hasOwnProperty.call(req.body, 'name')) {
      if (typeof req.body.name !== 'string' || req.body.name.trim().length < 2) {
        return res.status(400).json({ success: false, message: 'Machinery name must be at least 2 characters.' });
      }
      updates.name = req.body.name.trim();
    }
    if (Object.prototype.hasOwnProperty.call(req.body, 'category')) {
      if (typeof req.body.category !== 'string' || !req.body.category.trim()) {
        return res.status(400).json({ success: false, message: 'Provide a valid category.' });
      }
      updates.category = req.body.category.trim();
    }
    if (Object.prototype.hasOwnProperty.call(req.body, 'description')) {
      if (typeof req.body.description !== 'string') {
        return res.status(400).json({ success: false, message: 'Description must be text.' });
      }
      updates.description = req.body.description.trim();
    }
    if (Object.prototype.hasOwnProperty.call(req.body, 'pricePerDay')) {
      if (typeof req.body.pricePerDay !== 'number' || !Number.isFinite(req.body.pricePerDay) || req.body.pricePerDay < 0) {
        return res.status(400).json({ success: false, message: 'Daily price must be a non-negative number.' });
      }
      updates.pricePerDay = req.body.pricePerDay;
    }
    if (Object.prototype.hasOwnProperty.call(req.body, 'location')) {
      if (typeof req.body.location !== 'string' || !req.body.location.trim()) {
        return res.status(400).json({ success: false, message: 'Provide a valid location.' });
      }
      updates.location = req.body.location.trim();
    }
    if (Object.prototype.hasOwnProperty.call(req.body, 'availability')) {
      if (typeof req.body.availability !== 'boolean') {
        return res.status(400).json({ success: false, message: 'Availability must be a boolean.' });
      }
      updates.availability = req.body.availability;
    }
    if (Object.prototype.hasOwnProperty.call(req.body, 'maintenanceStatus')) {
      if (!validMaintenance.includes(req.body.maintenanceStatus)) {
        return res.status(400).json({ success: false, message: 'Provide a valid maintenance status.' });
      }
      updates.maintenanceStatus = req.body.maintenanceStatus;
      if (req.body.maintenanceStatus === 'operational' && !Object.prototype.hasOwnProperty.call(req.body, 'lastServicedAt')) {
        updates.lastServicedAt = new Date();
      }
    }
    if (Object.prototype.hasOwnProperty.call(req.body, 'serviceNotes')) {
      if (typeof req.body.serviceNotes !== 'string') {
        return res.status(400).json({ success: false, message: 'Service notes must be text.' });
      }
      updates.serviceNotes = req.body.serviceNotes.trim();
    }
    if (Object.prototype.hasOwnProperty.call(req.body, 'lastServicedAt')) {
      if (req.body.lastServicedAt === null) {
        updates.lastServicedAt = null;
      } else {
        const parsedDate = new Date(req.body.lastServicedAt);
        if (!Number.isFinite(parsedDate.getTime())) {
          return res.status(400).json({ success: false, message: 'Provide a valid last serviced date.' });
        }
        updates.lastServicedAt = parsedDate;
      }
    }
    if (!Object.keys(updates).length) return res.status(400).json({ success: false, message: 'No editable fields were provided.' });
    const existing = await Machinery.findOne({ _id: req.params.id, ownerId: req.user.id });
    if (!existing) return res.status(404).json({ success: false, message: 'Machinery not found for this owner.' });
    const previousAvailability = existing.availability;

    const machinery = await Machinery.findOneAndUpdate(
      { _id: req.params.id, ownerId: req.user.id },
      updates,
      { returnDocument: 'after', runValidators: true },
    ).populate('ownerId', 'fullName location');
    if (!machinery) return res.status(404).json({ success: false, message: 'Machinery not found for this owner.' });

    if (
      Object.prototype.hasOwnProperty.call(updates, 'availability') &&
      updates.availability !== previousAvailability
    ) {
      const stateLabel = updates.availability ? 'available for rent' : 'unavailable';
      await createNotification({
        userId: req.user.id,
        title: 'Machinery Availability Updated',
        message: `${machinery.name} is now marked ${stateLabel}.`,
        type: 'machinery_availability',
        relatedMachineryId: machinery._id,
      });

      if (!updates.availability) {
        const affectedBookings = await Booking.find({
          machineryId: machinery._id,
          bookingStatus: { $in: ['pending', 'confirmed'] },
        }).select('farmerId');
        const notifiedFarmers = new Set();
        for (const booking of affectedBookings) {
          const farmerIdStr = booking.farmerId.toString();
          if (notifiedFarmers.has(farmerIdStr)) continue;
          notifiedFarmers.add(farmerIdStr);
          await createNotification({
            userId: booking.farmerId,
            title: 'Machinery Availability Changed',
            message: `${machinery.name} has been marked unavailable by the owner. Please check your booking status.`,
            type: 'machinery_availability',
            relatedMachineryId: machinery._id,
          });
        }
      }
    }

    return res.json({ success: true, message: 'Machinery updated.', data: { machinery } });
  } catch (error) {
    return next(error);
  }
});

router.delete('/:id', authenticate, allowRoles('owner'), async (req, res, next) => {
  try {
    if (!validId(req.params.id)) return res.status(400).json({ success: false, message: 'Invalid machinery ID.' });
    const machinery = await Machinery.findOne({ _id: req.params.id, ownerId: req.user.id });
    if (!machinery) return res.status(404).json({ success: false, message: 'Machinery not found for this owner.' });
    const hasBookings = await Booking.exists({ machineryId: req.params.id });
    if (hasBookings) {
      return res.status(409).json({ success: false, message: 'Machinery with booking history cannot be deleted.' });
    }
    await machinery.deleteOne();
    return res.json({ success: true, message: 'Machinery deleted.' });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
