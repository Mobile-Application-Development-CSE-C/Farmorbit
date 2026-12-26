# Experiment 3 — Database Application (FarmOrbit)

## 1. Experiment Number
Experiment 3

## 2. Experiment Title
Database Application (FarmOrbit — Agricultural Machinery Rental and Sharing Platform)

## 3. Syllabus Problem Statement
> "Develop an application that makes use of databases."

## 4. Aim
To design and implement a full-stack database-backed Flutter mobile/web application (**FarmOrbit**) that allows farmers to discover and book agricultural machinery and machinery owners to manage equipment listings, availability, bookings, returns, and maintenance using **Node.js**, **Express.js**, and **MongoDB Atlas (`FarmOrbitMAD`)**.

## 5. Software Requirements
- Windows / macOS / Linux PC
- Visual Studio Code (Android Studio not required for web preview)
- Flutter SDK (`Dart ^3.11.3`)
- Google Chrome (for Flutter Web preview)
- Node.js (`>= 20.19.0`) and npm
- MongoDB Atlas account / reachable cluster hosting the `FarmOrbitMAD` database

## 6. Technologies Used
- **Frontend**: Flutter, Dart, Material 3, `http`, `shared_preferences`
- **Backend**: Node.js, Express.js, CORS, Mongoose 9, `bcryptjs`, `jsonwebtoken`, `dotenv`
- **Database**: MongoDB Atlas — database **`FarmOrbitMAD`**
  - Collections: `users`, `machineries`, `bookings`
  - *(Note: Separate Web Programming database `FarmOrbit` is NOT used or modified by this project.)*

## 7. Architecture & Implementation Details

```text
Flutter App (Chrome / Android)
   │  HTTP JSON + JWT Bearer Token (ApiService)
   ▼
Node.js / Express REST API (http://localhost:5000/api)
   │  Auth Middleware (JWT + Role-Based Access Control)
   │  Mongoose ODM (User, Machinery, Booking)
   ▼
MongoDB Atlas — FarmOrbitMAD
   ├── users        (bcrypt-hashed passwords, farmer/owner roles)
   ├── machineries  (ObjectId ownerId ref, pricePerDay, availability, maintenance)
   └── bookings     (ObjectId farmerId & machineryId refs, dates, totalCost, status)
```

### Implemented Features
- **Authentication & Profiles** (`POST /api/auth/register`, `POST /api/auth/login`, `GET /api/auth/me`, `PUT /api/auth/profile`)
  - Role-based Farmer & Machinery Owner registration and login with bcrypt password hashing and JWT tokens.
  - Persistent session restore (`Keep me signed in`) using `shared_preferences`.
  - Editable user profiles stored in MongoDB.
- **Machinery Management** (`GET /api/machinery`, `GET /api/machinery/:id`, `GET /api/machinery/my`, `POST /api/machinery`, `PUT /api/machinery/:id`, `DELETE /api/machinery/:id`)
  - Owner CRUD (add, edit, delete with booking-history protection, availability toggle, maintenance status & notes).
  - Farmer discovery with search, category filter chips, and detailed booking view.
- **Booking & Rental Lifecycle** (`POST /api/bookings`, `GET /api/bookings/my`, `PATCH /api/bookings/:id/status`)
  - Server-validated future dates, overlap prevention (`409`), and server-computed `totalCost = days × pricePerDay`.
  - Owner booking review (`confirmed` / `rejected`), return tracking (`completed` with condition status & return notes), and overdue detection.
  - Farmer booking history with status filters and cancellation on `pending` bookings.
- **Additional Implemented Modules**
  - Transparent daily/hourly **Cost Estimator** with separate optional transport and operator charge lines.
  - **Smart Field-to-Machine Recommendation** matching against real MongoDB listings.
  - Owner **Earnings & Utilisation** analytics computed live from confirmed/completed bookings.
  - Live **Notifications** derived from booking, overdue, and maintenance states.
  - Operator/transport request flags stored on booking documents, and Group Rental split-cost preview.

### Current Limitations / Planned Enhancements
- Before/after condition **photo uploads** require cloud object storage (not yet integrated).
- Voice-based booking, multi-farmer split-billing checkout, standalone operator directory, and external repair mechanic marketplace are not backed by separate collections yet.
- For production mobile builds, upgrading token persistence from `shared_preferences` to `flutter_secure_storage` is recommended.

### Security & Environment Configuration
Never commit or expose real credentials, database URIs, passwords, or JWT secrets. Configure `backend/.env` locally using `backend/.env.example` as a template:
- `PORT=5000`
- `MONGODB_URI=mongodb+srv://<username>:<password>@<cluster-host>/FarmOrbitMAD?retryWrites=true&w=majority`
- `JWT_SECRET=<your-long-random-secret>`
- `JWT_EXPIRES_IN=7d`

`backend/.env` and `backend/node_modules/` are ignored by `.gitignore`.

## 8. Important Flutter Widgets & Concepts Used
- `MaterialApp`, `ThemeData` (Material 3, green-and-cream agricultural palette)
- `Scaffold`, `AppBar`, `Drawer`, `RefreshIndicator`, `ListView`, `GridView.count`
- `Form`, `TextFormField`, `DropdownButtonFormField`, `ChoiceChip`, `SwitchListTile`, `CheckboxListTile`
- `AlertDialog`, `showDatePicker`, `SnackBar`, `Navigator` (`push`, `pushAndRemoveUntil`)
- Async state management with `Future`, `async`/`await`, `setState`, loading/error/empty states
- REST API service layer (`ApiService`, `AuthService`, `MachineryService`, `BookingService`)
- Model serialization (`UserModel`, `MachineryModel`, `BookingModel`)

## 9. Steps to Run the Application (PowerShell)

**Terminal 1 — Start the Node.js Backend:**
```powershell
cd "D:\MADFLUTTER\EXP 3\backend"
# Copy .env.example to .env and configure your MongoDB Atlas URI for FarmOrbitMAD (if not already present)
npm install
npm start
```
Verify the health endpoint:
```powershell
Invoke-RestMethod http://localhost:5000/api/health
```

**Terminal 2 — Run the Flutter App in Chrome:**
```powershell
cd "D:\MADFLUTTER\EXP 3"
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5000/api
```

**Run Static Analysis & Tests:**
```powershell
cd "D:\MADFLUTTER\EXP 3"
flutter analyze
flutter test
flutter build web --no-tree-shake-icons
```

## 10. Expected Output Description
1. Landing page displaying FarmOrbit branding, hero card, Farmer/Owner login buttons, and registration link.
2. Working registration and login backed by MongoDB Atlas (`FarmOrbitMAD.users`) with role-based routing.
3. Owner dashboard allowing machinery creation, editing, deletion, availability toggling, maintenance tracking, booking confirmation/rejection, return tracking, and earnings analytics.
4. Farmer dashboard displaying live machinery from MongoDB, search/category filtering, machinery details, booking creation with calculated total cost, booking history/status updates, cost estimator, recommendations, notifications, and editable profile.
5. Note: `lib/main_backup.dart` is preserved as an untouched historical backup.

## 11. Output Screenshot Folder Location
Save actual screenshots captured while running the application inside:

```text
EXP 3/images(output)/
```

*(Keep this folder empty until you manually place your real running screenshots there.)*
