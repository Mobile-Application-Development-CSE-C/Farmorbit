# Experiment 1 — Login and Landing Page (FarmOrbit)

## 1. Experiment Number
Experiment 1

## 2. Experiment Title
Login and Landing Page

## 3. Syllabus Problem Statement
> "Implement an application with basic Login and Landing Page creation."

## 4. Aim
To design and implement the original **FarmOrbit** Landing Page and Login Page in Flutter with role selection, input validation, password visibility toggle, Remember me option, Register navigation, and clear success/error messages.

## 5. Software Requirements
- Visual Studio Code (Android Studio not required for web preview)
- Flutter SDK (`Dart ^3.11.3`)
- Google Chrome (for Flutter Web preview)

## 6. Technologies Used
- Flutter, Dart, Material 3 (green-and-cream agricultural palette: `#183D2A`, `#245C3A`, `#F7F8F2`, `#EAF1E7`, `#E6A83B`)

## 7. Implementation Details
Matches the original **EXP 1** FarmOrbit reference screenshots:
1. **Landing Page**: `FarmOrbit` brand header, dark forest hero card with `"SMART AGRICULTURE PLATFORM"`, `"Grow More. Share Smarter."`, gold tractor icon, `"Get Started  →"` button, `"Why FarmOrbit?"` feature cards (`Smart Machinery Sharing`, `Affordable Rentals`, `Easy Booking`), and footer tagline.
2. **Login Page**: Dark forest AppBar, tractor icon, `"Welcome Back!"`, selectable **Farmer / Owner** role cards, Email Address input with regex validation, Password input with visibility toggle, `"Remember me"` checkbox, dark forest `"Login"` button, `"Don't have an account? Register"` link, and feedback SnackBars.
3. **Register Page & Welcome Page**: Included for complete standalone navigation flow (UI-only validation — no backend/database in EXP 1).

## 8. Important Flutter Widgets & Concepts Used
- `MaterialApp`, `ThemeData`, `Scaffold`, `AppBar`, `SafeArea`, `SingleChildScrollView`
- `Form`, `GlobalKey<FormState>`, `TextFormField`, `TextEditingController`, `obscureText`
- `CheckboxListTile`, `FilledButton`, `InkWell`, `GestureDetector`, `DropdownButtonFormField`
- `Navigator.push`, `Navigator.pushReplacement`, `Navigator.pushAndRemoveUntil`, `SnackBar`

## 9. Steps to Run the Application (PowerShell)
```powershell
cd "D:\MADFLUTTER\EXP 1"
flutter pub get
flutter run -d chrome
```
Analysis, tests, and web build:
```powershell
flutter analyze
flutter test
flutter build web --no-tree-shake-icons
```

## 10. Expected Output Description
1. Green-and-cream **FarmOrbit** Landing Page with hero card and `"Get Started  →"` button.
2. **Login** screen with Farmer/Owner toggle, email/password validation, password eye icon toggle, `"Remember me"`, and `"Register"` link.
3. Submitting valid credentials displays a success SnackBar and opens the Welcome confirmation screen with Logout.

## 11. Output Screenshot Folder Location
```text
EXP 1/images(output)/
```
*(Keep this folder empty until you manually place your real running screenshots there.)*
