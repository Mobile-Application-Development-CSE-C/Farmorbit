const mongoose = require('mongoose');

const machinerySchema = new mongoose.Schema({
  name: { type: String, required: true, trim: true, minlength: 2, maxlength: 100 },
  category: { type: String, required: true, trim: true, maxlength: 60 },
  description: { type: String, trim: true, maxlength: 1000, default: '' },
  pricePerDay: { type: Number, required: true, min: 0 },
  location: { type: String, required: true, trim: true, maxlength: 120 },
  availability: { type: Boolean, default: true },
  maintenanceStatus: {
    type: String,
    enum: ['operational', 'maintenance_due', 'under_repair'],
    default: 'operational',
  },
  serviceNotes: { type: String, trim: true, maxlength: 500, default: '' },
  lastServicedAt: { type: Date, default: null },
  coordinates: {
    latitude: { type: Number, default: null },
    longitude: { type: Number, default: null },
    accuracy: { type: Number, default: null },
    updatedAt: { type: Date, default: null },
  },
  ownerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
}, { timestamps: { createdAt: 'createdAt', updatedAt: 'updatedAt' }, collection: 'machineries'});

machinerySchema.index({ 'coordinates.latitude': 1, 'coordinates.longitude': 1 });

module.exports = mongoose.model('Machinery', machinerySchema);
