const EARTH_RADIUS_KM = 6371.0;

function isValidCoords(lat, lng) {
  return (
    typeof lat === 'number' &&
    typeof lng === 'number' &&
    Number.isFinite(lat) &&
    Number.isFinite(lng) &&
    lat >= -90 &&
    lat <= 90 &&
    lng >= -180 &&
    lng <= 180
  );
}

function parseOptionalNumber(raw) {
  if (raw === undefined || raw === null || raw === '') return null;
  const num = Number(raw);
  return Number.isFinite(num) ? num : NaN;
}

function toRadians(deg) {
  return (deg * Math.PI) / 180;
}

/**
 * Great-circle (straight-line) distance between two WGS-84 coordinates in km.
 * NOTE: This is straight-line Haversine distance, NOT driving road distance.
 */
function haversineDistanceKm(lat1, lng1, lat2, lng2) {
  if (!isValidCoords(lat1, lng1) || !isValidCoords(lat2, lng2)) return null;
  const dLat = toRadians(lat2 - lat1);
  const dLng = toRadians(lng2 - lng1);
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRadians(lat1)) *
      Math.cos(toRadians(lat2)) *
      Math.sin(dLng / 2) *
      Math.sin(dLng / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return EARTH_RADIUS_KM * c;
}

module.exports = {
  isValidCoords,
  parseOptionalNumber,
  haversineDistanceKm,
};
