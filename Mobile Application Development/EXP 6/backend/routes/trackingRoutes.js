const express = require('express');
const mongoose = require('mongoose');
const Booking = require('../models/Booking');
const DeliveryTracking = require('../models/DeliveryTracking');
const User = require('../models/User');
const { authenticate } = require('../middleware/authMiddleware');
const { createNotification } = require('../utils/notify');
const { isValidCoords, haversineDistanceKm } = require('../utils/geo');

const router = express.Router();
const validId = (id) => mongoose.Types.ObjectId.isValid(id);

const STALE_THRESHOLD_MS = 90 * 1000;
const APPROACHING_KM = 0.5;
const ARRIVED_KM = 0.1;

const ALLOWED_TRANSITIONS = {
  booking_confirmed: ['machinery_preparation', 'dispatched'],
  machinery_preparation: ['dispatched'],
  dispatched: ['on_the_way', 'approaching_destination', 'arrived_at_farm'],
  on_the_way: ['approaching_destination', 'arrived_at_farm'],
  approaching_destination: ['arrived_at_farm'],
  arrived_at_farm: ['delivery_completed'],
  delivery_completed: [],
};

const STATUS_LABELS = {
  booking_confirmed: 'Booking Confirmed',
  machinery_preparation: 'Machinery Preparation',
  dispatched: 'Dispatched',
  on_the_way: 'On the Way',
  approaching_destination: 'Approaching Destination',
  arrived_at_farm: 'Arrived at Farm',
  delivery_completed: 'Delivery Completed',
};

async function loadAuthorizedBooking(bookingId, userId) {
  if (!validId(bookingId)) {
    return { errorStatus: 400, errorMessage: 'Invalid booking ID.' };
  }
  const booking = await Booking.findById(bookingId)
    .populate('machineryId', 'name category pricePerDay location ownerId coordinates')
    .populate('farmerId', 'fullName email phoneNumber location locationCoords');
  if (!booking || !booking.machineryId) {
    return { errorStatus: 404, errorMessage: 'Booking not found.' };
  }
  const farmerIdStr = booking.farmerId?._id?.toString() || booking.farmerId?.toString();
  const ownerIdStr = booking.machineryId?.ownerId?.toString();
  const isFarmer = farmerIdStr === userId;
  const isOwner = ownerIdStr === userId;
  if (!isFarmer && !isOwner) {
    return { errorStatus: 403, errorMessage: 'You are not authorized to access tracking for this booking.' };
  }
  return { booking, isFarmer, isOwner, farmerIdStr, ownerIdStr };
}

async function ensureTrackingRecord(booking, ownerIdStr, farmerIdStr) {
  let tracking = await DeliveryTracking.findOne({ bookingId: booking._id });
  if (tracking) return tracking;

  const mCoords = booking.machineryId?.coordinates || {};
  const hasPickup = isValidCoords(mCoords.latitude, mCoords.longitude);
  const fCoords = booking.farmerId?.locationCoords || {};
  const hasDest = isValidCoords(fCoords.latitude, fCoords.longitude);

  tracking = await DeliveryTracking.create({
    bookingId: booking._id,
    ownerId: ownerIdStr,
    farmerId: farmerIdStr,
    machineryId: booking.machineryId._id,
    pickupLatitude: hasPickup ? mCoords.latitude : null,
    pickupLongitude: hasPickup ? mCoords.longitude : null,
    destinationLatitude: hasDest ? fCoords.latitude : null,
    destinationLongitude: hasDest ? fCoords.longitude : null,
    deliveryStatus: booking.bookingStatus === 'completed' ? 'delivery_completed' : 'booking_confirmed',
    completedAt: booking.bookingStatus === 'completed' ? booking.returnedAt || new Date() : null,
    statusHistory: [
      {
        status: booking.bookingStatus === 'completed' ? 'delivery_completed' : 'booking_confirmed',
        updatedAt: booking.createdAt || new Date(),
        note: 'Tracking record initialized',
      },
    ],
  });
  return tracking;
}

function serializeTracking(tracking, booking) {
  const hasCurrent = isValidCoords(tracking.currentLatitude, tracking.currentLongitude);
  const hasDest = isValidCoords(tracking.destinationLatitude, tracking.destinationLongitude);
  const hasPickup = isValidCoords(tracking.pickupLatitude, tracking.pickupLongitude);
  const straightLineRemainingKm =
    hasCurrent && hasDest
      ? Number(
          haversineDistanceKm(
            tracking.currentLatitude,
            tracking.currentLongitude,
            tracking.destinationLatitude,
            tracking.destinationLongitude
          ).toFixed(2)
        )
      : null;

  const isStale = Boolean(
    tracking.sharingActive &&
      tracking.lastUpdatedAt &&
      Date.now() - new Date(tracking.lastUpdatedAt).getTime() > STALE_THRESHOLD_MS
  );

  return {
    id: tracking._id,
    bookingId: tracking.bookingId,
    ownerId: tracking.ownerId,
    farmerId: tracking.farmerId,
    machineryId: tracking.machineryId,
    machineryName: booking.machineryId?.name || 'Machinery',
    machineryLocation: booking.machineryId?.location || '',
    farmerName: booking.farmerId?.fullName || 'Farmer',
    bookingStatus: booking.bookingStatus,
    pickupLatitude: hasPickup ? tracking.pickupLatitude : null,
    pickupLongitude: hasPickup ? tracking.pickupLongitude : null,
    destinationLatitude: hasDest ? tracking.destinationLatitude : null,
    destinationLongitude: hasDest ? tracking.destinationLongitude : null,
    currentLatitude: hasCurrent ? tracking.currentLatitude : null,
    currentLongitude: hasCurrent ? tracking.currentLongitude : null,
    currentAccuracy: tracking.currentAccuracy,
    deliveryStatus: tracking.deliveryStatus,
    allowedNextStatuses: ALLOWED_TRANSITIONS[tracking.deliveryStatus] || [],
    sharingActive: tracking.sharingActive,
    isStale,
    straightLineRemainingKm,
    distanceMethod: straightLineRemainingKm !== null ? 'haversine_straight_line' : null,
    dispatchedAt: tracking.dispatchedAt,
    arrivedAt: tracking.arrivedAt,
    completedAt: tracking.completedAt,
    lastUpdatedAt: tracking.lastUpdatedAt,
    statusHistory: tracking.statusHistory || [],
  };
}

router.get('/:bookingId', authenticate, async (req, res, next) => {
  try {
    const authz = await loadAuthorizedBooking(req.params.bookingId, req.user.id);
    if (authz.errorStatus) {
      return res.status(authz.errorStatus).json({ success: false, message: authz.errorMessage });
    }
    const tracking = await ensureTrackingRecord(authz.booking, authz.ownerIdStr, authz.farmerIdStr);
    return res.json({
      success: true,
      data: { tracking: serializeTracking(tracking, authz.booking) },
    });
  } catch (error) {
    return next(error);
  }
});

router.put('/:bookingId/destination', authenticate, async (req, res, next) => {
  try {
    const authz = await loadAuthorizedBooking(req.params.bookingId, req.user.id);
    if (authz.errorStatus) {
      return res.status(authz.errorStatus).json({ success: false, message: authz.errorMessage });
    }
    if (!authz.isFarmer) {
      return res.status(403).json({
        success: false,
        message: 'Only the farmer who created this booking can update its delivery destination.',
      });
    }
    const { latitude, longitude } = req.body;
    if (!isValidCoords(latitude, longitude)) {
      return res.status(400).json({
        success: false,
        message: 'Provide valid destination latitude [-90, 90] and longitude [-180, 180].',
      });
    }

    const tracking = await ensureTrackingRecord(authz.booking, authz.ownerIdStr, authz.farmerIdStr);
    tracking.destinationLatitude = latitude;
    tracking.destinationLongitude = longitude;
    // Reset proximity alerts if farmer updated the delivery destination
    tracking.approachingAlertSent = false;
    tracking.arrivedAlertSent = false;
    await tracking.save();

    return res.json({
      success: true,
      message: 'Delivery destination updated.',
      data: { tracking: serializeTracking(tracking, authz.booking) },
    });
  } catch (error) {
    return next(error);
  }
});

router.patch('/:bookingId/status', authenticate, async (req, res, next) => {
  try {
    const authz = await loadAuthorizedBooking(req.params.bookingId, req.user.id);
    if (authz.errorStatus) {
      return res.status(authz.errorStatus).json({ success: false, message: authz.errorMessage });
    }
    if (!authz.isOwner) {
      return res.status(403).json({
        success: false,
        message: 'Only the machinery owner can update delivery status.',
      });
    }
    if (!['confirmed', 'completed'].includes(authz.booking.bookingStatus)) {
      return res.status(409).json({
        success: false,
        message: 'Delivery tracking can only advance for confirmed bookings.',
      });
    }

    const { status, note = '' } = req.body;
    if (typeof status !== 'string' || !DeliveryTracking.DELIVERY_STATUSES.includes(status)) {
      return res.status(400).json({ success: false, message: 'Invalid delivery status.' });
    }
    if (typeof note !== 'string') {
      return res.status(400).json({ success: false, message: 'Note must be text.' });
    }

    const tracking = await ensureTrackingRecord(authz.booking, authz.ownerIdStr, authz.farmerIdStr);
    const allowed = ALLOWED_TRANSITIONS[tracking.deliveryStatus] || [];
    if (!allowed.includes(status)) {
      return res.status(409).json({
        success: false,
        message: `Invalid transition from ${tracking.deliveryStatus} to ${status}.`,
      });
    }

    const now = new Date();
    tracking.deliveryStatus = status;
    tracking.statusHistory.push({
      status,
      updatedAt: now,
      note: note.trim().slice(0, 240) || `Updated to ${STATUS_LABELS[status] || status}`,
    });
    if (tracking.statusHistory.length > 30) {
      tracking.statusHistory = tracking.statusHistory.slice(-30);
    }

    if (status === 'dispatched') {
      tracking.dispatchedAt = tracking.dispatchedAt || now;
      await createNotification({
        userId: authz.farmerIdStr,
        title: 'Machinery Dispatched',
        message: `${authz.booking.machineryId.name} has been dispatched for delivery to your farm.`,
        type: 'delivery_dispatched',
        relatedBookingId: authz.booking._id,
        relatedMachineryId: authz.booking.machineryId._id,
      });
    } else if (status === 'approaching_destination' && !tracking.approachingAlertSent) {
      tracking.approachingAlertSent = true;
      await createNotification({
        userId: authz.farmerIdStr,
        title: 'Machinery Approaching',
        message: `${authz.booking.machineryId.name} is approaching your delivery destination.`,
        type: 'delivery_approaching',
        relatedBookingId: authz.booking._id,
        relatedMachineryId: authz.booking.machineryId._id,
      });
    } else if (status === 'arrived_at_farm') {
      tracking.arrivedAt = tracking.arrivedAt || now;
      if (!tracking.arrivedAlertSent) {
        tracking.arrivedAlertSent = true;
        await createNotification({
          userId: authz.farmerIdStr,
          title: 'Machinery Arrived at Farm',
          message: `${authz.booking.machineryId.name} has arrived at your farm destination.`,
          type: 'delivery_arrived',
          relatedBookingId: authz.booking._id,
          relatedMachineryId: authz.booking.machineryId._id,
        });
      }
    } else if (status === 'delivery_completed') {
      tracking.completedAt = now;
      tracking.sharingActive = false;
      if (authz.booking.bookingStatus === 'confirmed') {
        authz.booking.bookingStatus = 'completed';
        authz.booking.returnedAt = authz.booking.returnedAt || now;
        await authz.booking.save();
      }
      await createNotification({
        userId: authz.farmerIdStr,
        title: 'Delivery Completed',
        message: `Delivery for ${authz.booking.machineryId.name} is complete. Live location sharing has stopped.`,
        type: 'delivery_completed',
        relatedBookingId: authz.booking._id,
        relatedMachineryId: authz.booking.machineryId._id,
      });
    }

    await tracking.save();

    return res.json({
      success: true,
      message: `Delivery status updated to ${STATUS_LABELS[status] || status}.`,
      data: { tracking: serializeTracking(tracking, authz.booking) },
    });
  } catch (error) {
    return next(error);
  }
});

router.post('/:bookingId/location', authenticate, async (req, res, next) => {
  try {
    const authz = await loadAuthorizedBooking(req.params.bookingId, req.user.id);
    if (authz.errorStatus) {
      return res.status(authz.errorStatus).json({ success: false, message: authz.errorMessage });
    }
    if (!authz.isOwner) {
      return res.status(403).json({
        success: false,
        message: 'Only the machinery owner can publish live delivery coordinates.',
      });
    }

    const tracking = await ensureTrackingRecord(authz.booking, authz.ownerIdStr, authz.farmerIdStr);
    const {
      latitude = null,
      longitude = null,
      accuracy = null,
      sharingActive = true,
    } = req.body;

    if (typeof sharingActive !== 'boolean') {
      return res.status(400).json({ success: false, message: 'sharingActive must be a boolean.' });
    }

    const hasCoords = latitude !== null && longitude !== null;
    if (sharingActive && !isValidCoords(latitude, longitude)) {
      return res.status(400).json({
        success: false,
        message: 'Valid latitude and longitude are required while sharing is active.',
      });
    }
    if (hasCoords && !isValidCoords(latitude, longitude)) {
      return res.status(400).json({
        success: false,
        message: 'Latitude must be in [-90, 90] and longitude in [-180, 180].',
      });
    }
    if (accuracy !== null && (typeof accuracy !== 'number' || !Number.isFinite(accuracy) || accuracy < 0)) {
      return res.status(400).json({
        success: false,
        message: 'Accuracy must be a non-negative number or null.',
      });
    }

    const now = new Date();
    const wasSharing = tracking.sharingActive;
    tracking.sharingActive = sharingActive;

    if (hasCoords) {
      tracking.currentLatitude = latitude;
      tracking.currentLongitude = longitude;
      tracking.currentAccuracy = accuracy;
      tracking.lastUpdatedAt = now;
      if (!isValidCoords(tracking.pickupLatitude, tracking.pickupLongitude)) {
        tracking.pickupLatitude = latitude;
        tracking.pickupLongitude = longitude;
      }
      await User.findByIdAndUpdate(authz.ownerIdStr, {
        $set: {
          'locationCoords.latitude': latitude,
          'locationCoords.longitude': longitude,
          'locationCoords.accuracy': accuracy,
          'locationCoords.updatedAt': now,
          'locationCoords.sharingActive': sharingActive,
        },
      });
    } else {
      await User.findByIdAndUpdate(authz.ownerIdStr, {
        $set: { 'locationCoords.sharingActive': sharingActive },
      });
    }

    if (sharingActive) {
      tracking.stoppedAlertSent = false;
      if (tracking.deliveryStatus === 'dispatched') {
        tracking.deliveryStatus = 'on_the_way';
        tracking.statusHistory.push({
          status: 'on_the_way',
          updatedAt: now,
          note: 'Live GPS updates active',
        });
      }

      if (hasCoords && isValidCoords(tracking.destinationLatitude, tracking.destinationLongitude)) {
        const distKm = haversineDistanceKm(
          latitude,
          longitude,
          tracking.destinationLatitude,
          tracking.destinationLongitude
        );
        if (distKm !== null && distKm <= APPROACHING_KM) {
          if (['dispatched', 'on_the_way'].includes(tracking.deliveryStatus)) {
            tracking.deliveryStatus = 'approaching_destination';
            tracking.statusHistory.push({
              status: 'approaching_destination',
              updatedAt: now,
              note: `Within ${Math.round(distKm * 1000)}m (straight-line) of destination`,
            });
          }
          if (!tracking.approachingAlertSent) {
            tracking.approachingAlertSent = true;
            await createNotification({
              userId: authz.farmerIdStr,
              title: 'Machinery Approaching',
              message: `${authz.booking.machineryId.name} is within 500 m (straight-line) of your farm destination.`,
              type: 'delivery_approaching',
              relatedBookingId: authz.booking._id,
              relatedMachineryId: authz.booking.machineryId._id,
            });
          }
        }
        if (distKm !== null && distKm <= ARRIVED_KM && !tracking.arrivedAlertSent) {
          tracking.arrivedAlertSent = true;
          await createNotification({
            userId: authz.farmerIdStr,
            title: 'Machinery Near Arrival Point',
            message: `${authz.booking.machineryId.name} is within 100 m (straight-line) of your farm destination.`,
            type: 'delivery_arrived',
            relatedBookingId: authz.booking._id,
            relatedMachineryId: authz.booking.machineryId._id,
          });
        }
      }
    } else if (wasSharing && !tracking.stoppedAlertSent && tracking.deliveryStatus !== 'delivery_completed') {
      tracking.stoppedAlertSent = true;
      await createNotification({
        userId: authz.farmerIdStr,
        title: 'Live Tracking Stopped',
        message: `The owner stopped sharing live location for ${authz.booking.machineryId.name}. Last known coordinates remain displayed.`,
        type: 'tracking_stopped',
        relatedBookingId: authz.booking._id,
        relatedMachineryId: authz.booking.machineryId._id,
      });
    }

    await tracking.save();

    return res.json({
      success: true,
      message: sharingActive ? 'Live location updated.' : 'Location sharing stopped.',
      data: { tracking: serializeTracking(tracking, authz.booking) },
    });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
