const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  fullName: { type: String, required: true, trim: true, minlength: 2, maxlength: 100 },
  email: { type: String, required: true, unique: true, lowercase: true, trim: true, maxlength: 254 },
  password: { type: String, required: true, minlength: 6, select: false },
  role: { type: String, required: true, enum: ['farmer', 'owner'] },
  phoneNumber: { type: String, trim: true, maxlength: 30, default: '' },
  location: { type: String, trim: true, maxlength: 120, default: '' },
  locationCoords: {
    latitude: { type: Number, default: null },
    longitude: { type: Number, default: null },
    accuracy: { type: Number, default: null },
    updatedAt: { type: Date, default: null },
    sharingActive: { type: Boolean, default: false },
  },
}, { timestamps: { createdAt: 'createdAt', updatedAt: 'updatedAt' }, collection: 'users' });

module.exports = mongoose.model('User', userSchema);
