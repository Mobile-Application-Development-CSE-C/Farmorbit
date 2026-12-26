const mongoose = require('mongoose');

const bookingSchema = new mongoose.Schema({
  farmerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  machineryId: { type: mongoose.Schema.Types.ObjectId, ref: 'Machinery', required: true },
  startDate: { type: Date, required: true },
  endDate: { type: Date, required: true },
  totalCost: { type: Number, required: true, min: 0 },
  bookingStatus: {
    type: String,
    enum: ['pending', 'confirmed', 'rejected', 'completed', 'cancelled'],
    default: 'pending',
  },
  operatorRequested: { type: Boolean, default: false },
  transportRequested: { type: Boolean, default: false },
  notes: { type: String, trim: true, maxlength: 500, default: '' },
  conditionStatus: {
    type: String,
    enum: ['', 'good', 'minor_wear', 'needs_repair'],
    default: '',
  },
  returnNotes: { type: String, trim: true, maxlength: 500, default: '' },
  returnedAt: { type: Date, default: null },
}, { timestamps: { createdAt: 'createdAt', updatedAt: 'updatedAt' }, collection: 'bookings' });

bookingSchema.index({ machineryId:  1, startDate: 1, endDate: 1, bookingStatus: 1 });

module.exports = mongoose.model('Booking', bookingSchema);
