const mongoose = require('mongoose');

const DELIVERY_STATUSES = [
  'booking_confirmed',
  'machinery_preparation',
  'dispatched',
  'on_the_way',
  'approaching_destination',
  'arrived_at_farm',
  'delivery_completed',
];

const statusHistorySchema = new mongoose.Schema(
  {
    status: { type: String, enum: DELIVERY_STATUSES, required: true },
    updatedAt: { type: Date, default: Date.now },
    note: { type: String, trim: true, maxlength: 240, default: '' },
  },
  { _id: false }
);

const deliveryTrackingSchema = new mongoose.Schema(
  {
    bookingId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Booking',
      required: true,
      unique: true,
      index: true,
    },
    ownerId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    farmerId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    machineryId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Machinery',
      required: true,
      index: true,
    },
    pickupLatitude: { type: Number, default: null },
    pickupLongitude: { type: Number, default: null },
    destinationLatitude: { type: Number, default: null },
    destinationLongitude: { type: Number, default: null },
    currentLatitude: { type: Number, default: null },
    currentLongitude: { type: Number, default: null },
    currentAccuracy: { type: Number, default: null },
    deliveryStatus: {
      type: String,
      enum: DELIVERY_STATUSES,
      default: 'booking_confirmed',
    },
    sharingActive: { type: Boolean, default: false },
    approachingAlertSent: { type: Boolean, default: false },
    arrivedAlertSent: { type: Boolean, default: false },
    stoppedAlertSent: { type: Boolean, default: false },
    dispatchedAt: { type: Date, default: null },
    arrivedAt: { type: Date, default: null },
    completedAt: { type: Date, default: null },
    lastUpdatedAt: { type: Date, default: null },
    statusHistory: { type: [statusHistorySchema], default: [] },
  },
  {
    timestamps: { createdAt: 'createdAt', updatedAt: 'updatedAt' },
    collection: 'delivery_trackings',
  }
);

deliveryTrackingSchema.statics.DELIVERY_STATUSES = DELIVERY_STATUSES;

module.exports = mongoose.model('DeliveryTracking', deliveryTrackingSchema);
