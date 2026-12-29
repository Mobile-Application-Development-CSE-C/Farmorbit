
const mongoose = require('mongoose');

async function connectDatabase() {
  const uri = process.env.MONGODB_URI;

  if (!uri) {
    throw new Error(
      'MONGODB_URI is not configured. Check your backend/.env file.'
    );
  }

  // Use the database specified in the MongoDB connection string
  await mongoose.connect(uri);

  console.log(
    `MongoDB connected: ${mongoose.connection.host}/${mongoose.connection.name}`
  );

  return mongoose.connection;
}

module.exports = connectDatabase;
