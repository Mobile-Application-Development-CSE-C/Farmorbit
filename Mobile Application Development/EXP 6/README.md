# FarmOrbit — MAD Experiment 6: Smart GPS Location, Nearby Machinery & Live Delivery Tracking

**Syllabus Topic:** *Develop a native application that uses GPS location information.*

This independent project builds on FarmOrbit (`EXP 5`) and upgrades it into the **FarmOrbit Smart Location & Machinery Tracking System** while preserving the exact existing green-and-cream UI theme (`#183D2A`, `#245C3A`, `#F7F8F2`, `#EAF1E7`, `#E6A83B`), dashboards, authentication, machinery management, bookings, notifications, and Dart Isolate background processing.

## Key Modules Implemented

1. **Real-Time Farmer & Owner GPS Location Manager (`lib/screens/gps_location_screen.dart`)**
   - Uses `geolocator` (`^14.0.0`) with explicit permission handling (`granted`, `denied`, `deniedForever`, `serviceDisabled`).
   - Clearly distinguishes **Browser Geolocation API (Chrome / Web)** from **Device GPS Hardware (Android / Mobile)**.
   - Real interactive **OpenStreetMap** (`flutter_map` + `latlong2`, no paid API key required).
   - Tap-on-map and manual coordinate entry to save Farmer **delivery destination** or Owner **operating location** to MongoDB (`PUT /api/auth/location`).
   - Owner **Share Operating Location** toggle persisted to `users.locationCoords.sharingActive`.
   - Live position stream (`distanceFilter: 5m`) with clean subscription disposal.

2. **Nearby Agricultural Machinery Finder (`lib/screens/nearby_machinery_screen.dart`)**
   - Queries `GET /api/machinery/nearby?lat=&lng=&maxKm=`.
   - Uses the exact **Haversine formula** for **straight-line distance** (clearly labeled as straight-line, never road distance).
   - Distance filters: **Within 5 km**, **Within 10 km**, **Within 25 km**, **Within 50 km**, **All Available**.
   - Sorts nearest-first; listings without valid coordinates display **`Location unavailable`** and are excluded from radius filters.
   - Interactive Map + List view with marker selection bottom sheet and **Book Now**.

3. **Live Machinery Dispatch & Delivery Tracking (`lib/screens/delivery_tracking_screen.dart`)**
   - **Owner:** Explicit consent dialog before sharing → live GPS stream publishing to `POST /api/tracking/:bookingId/location` → `Stop Live Location Sharing` → backend-validated status transitions.
   - **Farmer:** Live machinery marker, destination marker, **OSRM driving route polyline**, remaining **road distance & ETA** (clearly separated from straight-line Haversine distance), `Last updated` timestamp, **stale-location warning (> 90s)**, and honest **periodic polling (every 5s)** label (no WebSockets).
   - **7-step Delivery Status Timeline:** `booking_confirmed` → `machinery_preparation` → `dispatched` → `on_the_way` → `approaching_destination` → `arrived_at_farm` → `delivery_completed`.
   - **Distance & Arrival Alerts:** Reuses the existing `notifications` collection (`delivery_dispatched`, `delivery_approaching` within 500m, `delivery_arrived` within 100m, `delivery_completed`, `tracking_stopped`) with deduplication flags.

4. **Interactive Map Component (`lib/screens/farm_map_widget.dart`)**
   - OpenStreetMap tiles (`https://tile.openstreetmap.org/{z}/{x}/{y}.png`) with `© OpenStreetMap contributors` attribution.
   - Distinct color-coded markers for Farmer, Owner, Available Machinery, Dispatched Machinery, and Destination.
   - Zoom `+`/`-`, fit-markers recenter button, legend, and graceful offline tile-error fallback.

## Backend API Endpoints (Port `5001`, Database `FarmOrbitMAD`)

- `PUT /api/auth/location` — Save authenticated user coordinates & `sharingActive`.
- `GET /api/machinery/nearby?lat=&lng=&maxKm=&category=` — Public Haversine-sorted available machinery discovery (does not leak private owner live tracking coordinates).
- `PUT /api/machinery/:id/location` — Owner-only endpoint to set machinery operating coordinates.
- `GET /api/tracking/:bookingId` — Authorized farmer or owner of the booking only (`403` otherwise).
- `PUT /api/tracking/:bookingId/destination` — Farmer-only destination update.
- `PATCH /api/tracking/:bookingId/status` — Owner-only strict forward-only status transition.
- `POST /api/tracking/:bookingId/location` — Owner-only live GPS update & deduplicated proximity notifications.

## Testing in Chrome Without Android Studio

1. Start backend: `cd backend && npm start` (connects to MongoDB database **`FarmOrbitMAD`** on port `5001`).
2. Run Flutter Web: `flutter run -d chrome --web-port 8086`.
3. To test moving GPS coordinates in Chrome: open **DevTools → More tools → Sensors → Location** and switch coordinates (e.g., farm location vs nearby points).
4. Map attribution: Map tiles © OpenStreetMap contributors. Road routing powered by public OSRM API (`router.project-osrm.org`).

## Limitations
- Web uses **Browser Geolocation API** (Wi-Fi/IP/OS location), not raw GPS hardware. Physical Android hardware testing requires USB debugging on a real device (Android Studio / emulator not required).
- Live farmer tracking uses controlled **5-second periodic polling**, not WebSockets.
- Public OSRM routing is rate-limited; if unreachable, the UI honestly reports routing unavailable without fabricating road distances or ETAs.
- Existing `EXP 1`–`EXP 5` projects and the separate Web Programming `FarmOrbit` database are untouched.
