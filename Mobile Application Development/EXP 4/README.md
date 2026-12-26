# Experiment 4 — Notification Manager (FarmOrbit)

## 1. Experiment Number
Experiment 4

## 2. Experiment Title
Develop an application that makes use of Notification Manager (FarmOrbit)

## 3. Syllabus Problem Statement
> "Develop an application that makes use of Notification Manager."

## 4. Aim
To extend the existing **FarmOrbit** agricultural machinery rental application (copied independently from EXP 3) with full **Notification Manager** support, including permission handling, local/browser notifications, MongoDB persistence, event-driven triggers, unread badges, mark-read/delete/clear actions, and tap-to-navigate integration.

## 5. Software Requirements
- Visual Studio Code (Android Studio not required for web preview)
- Flutter SDK (`Dart ^3.11.3`)
- Google Chrome (for Flutter Web preview)
- Node.js (`>= 20.19.0`) and npm
- MongoDB Atlas cluster hosting the **`FarmOrbitMAD`** database (shared by MAD experiments)

## 6. Technologies Used
- **Frontend**: Flutter, Dart, Material 3, `http`, `shared_preferences`, `flutter_local_notifications` (Android/iOS/macOS), `web` (Browser Notification API on Flutter Web)
- **Backend**: Node.js, Express.js, Mongoose 9, JWT, `bcryptjs`, CORS, `dotenv`
- **Database**: MongoDB Atlas — **`FarmOrbitMAD`** (shared by MAD experiments) on port **`5001`**
  - Collections: `users`, `machineries`, `bookings`, **`notifications`**
  - *(The separate Web Programming `FarmOrbit` database is untouched. EXP 3 runs on port `5000` and EXP 4 runs on port `5001`.)*

## 7. Notification Manager Features Implemented
1. **Cross-Platform Permission & Local Delivery (`LocalNotificationManager`)**
   - **Flutter Web (Chrome)**: Uses the native Browser `Notification` API via `package:web` (`dart:js_interop`).
   - **Android / iOS**: Uses `flutter_local_notifications` with Android channel `farmorbit_notifications` (`FarmOrbit Notifications`, `Importance.high`) and `POST_NOTIFICATIONS` permission in `AndroidManifest.xml`.
   - Permission banner shows `GRANTED`, `DENIED`, `NOT REQUESTED`, or `UNSUPPORTED`, plus **Enable Notifications** and **Send Test Alert** buttons.
2. **Real Event Triggers**
   - Farmer creates booking → notifies **farmer** (`booking_created`) + **owner** (`booking_request`).
   - Owner accepts booking → notifies **farmer** (`booking_confirmed`).
   - Owner rejects booking → notifies **farmer** (`booking_rejected`).
   - Farmer cancels booking → notifies **farmer** & **owner** (`booking_cancelled`).
   - Owner completes rental return → notifies **farmer** (`booking_completed`).
   - Owner toggles machinery availability → notifies **owner**, and affected farmers with active pending/confirmed bookings if marked unavailable (`machinery_availability`).
3. **MongoDB Persistence & Authenticated API (`/api/notifications`)**
   - `GET /api/notifications` — user-scoped list + `unreadCount`
   - `PATCH /api/notifications/:id/read` — mark single notification read
   - `PATCH /api/notifications/read-all` — mark all unread read
   - `DELETE /api/notifications/:id` — delete single notification
   - `DELETE /api/notifications[?all=true]` — clear read (or all) notifications
4. **Integrated FarmOrbit UI (`NotificationsPanel`)**
   - Real unread badge on both Farmer and Owner AppBar notification bells.
   - Read/unread visual styling, relative/formatted timestamps, mark-as-read, mark-all-read, delete, clear read/all.
   - Tapping a notification marks it read and navigates directly to the existing Booking or Machinery screen.

## 8. Steps to Run the Application (PowerShell)

**Terminal 1 — Start EXP 4 Backend (port `5001`, DB `FarmOrbitMAD`):**
```powershell
cd "D:\MADFLUTTER\Mobile Application Development\EXP 4\backend"
npm install
npm start
```
Health check:
```powershell
Invoke-RestMethod http://localhost:5001/api/health
```

**Terminal 2 — Run EXP 4 Flutter Web in Chrome:**
```powershell
cd "D:\MADFLUTTER\Mobile Application Development\EXP 4"
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5001/api
```

**Verification Commands:**
```powershell
flutter analyze
flutter test
flutter build web --no-tree-shake-icons
```

## 9. Output Screenshot Folder
Save actual screenshots inside:
```text
EXP 4/images(output)/
```
*(Kept empty — no `.gitkeep`.)*

## 10. Security Notes
Never expose or commit `backend/.env`, MongoDB URIs, passwords, or JWT secrets. Use `backend/.env.example` as a safe template.
