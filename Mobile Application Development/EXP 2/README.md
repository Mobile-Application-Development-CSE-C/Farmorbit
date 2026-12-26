# Experiment 2 — Layout Managers and Event Listeners (FarmOrbit)

## 1. Experiment Number
Experiment 2

## 2. Experiment Title
Layout Managers and Event Listeners

## 3. Syllabus Problem Statement
> "Develop an application that uses Layout Managers and event listeners."

## 4. Aim
To implement the original **FarmOrbit Farmer Dashboard UI** demonstrating Flutter layout managers (`Row`, `Column`, `Container`, `Stack`, `Expanded`, `Flexible`, `GridView`) and event listeners (`onPressed`, `onTap`) with interactive state updates.

## 5. Software Requirements
- Visual Studio Code (Android Studio not required for web preview)
- Flutter SDK (`Dart ^3.11.3`)
- Google Chrome (for Flutter Web preview)

## 6. Technologies Used
- Flutter, Dart, Material 3 (green-and-cream agricultural palette: `#183D2A`, `#245C3A`, `#F7F8F2`, `#EAF1E7`, `#E6A83B`)

## 7. Implementation Details
Matches the original **EXP 2** FarmOrbit Farmer Dashboard & Drawer reference screenshots (standalone frontend using local demo items — no backend/database in EXP 2):
- **Farmer • Overview**: Gradient hero banner (`"Hello, Farmer! 🌱"`), **Quick Actions** 2×2 `GridView` (`Find Machinery`, `Smart Match`, `My Bookings`, `Group Rental`), and **Popular Machinery** cards (`Tractor`, `Harvester`, `Rotavator`, `Cultivator`) with `"View"` buttons.
- **Navigation Drawer**: Dark forest header (`"Farmer Account"`, `"Welcome to FarmOrbit"`) with all 10 menu items (`Overview`, `Find Machinery`, `Smart Recommendation`, `My Bookings`, `Group Rental`, `Find Operators`, `Transport Coordination`, `Cost Estimator`, `Notifications`, `My Profile`) and `Logout`.
- **Interactive Views**: Search & category filter chips in Find Machinery, Smart Recommendation form, Cost Estimator form, and `Stack`-based notification badge counter triggered by tapping `"View"`.

## 8. Important Flutter Widgets & Concepts Used
- Layout managers: `Row`, `Column`, `Container`, `Stack` + `Positioned`, `Expanded`, `Flexible`, `GridView.count`, `ListView`, `Wrap`
- Event listeners: `onPressed` (`IconButton`, `OutlinedButton`, `FilledButton`, `TextButton`), `onTap` (`InkWell`, `ListTile`), `onChanged` (`TextField`, `DropdownButtonFormField`), `onSelected` (`ChoiceChip`)
- State management: `StatefulWidget`, `setState`, `AlertDialog`, `SnackBar`

## 9. Steps to Run the Application (PowerShell)
```powershell
cd "D:\MADFLUTTER\EXP 2"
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
1. **Farmer • Overview** displaying the gradient greeting banner, 2×2 Quick Actions grid, and Popular Machinery cards with `"View"` buttons.
2. Navigation drawer matching `"Farmer Account"` and all 10 FarmOrbit farmer menu items.
3. Tapping Quick Action tiles, Drawer items, category chips, search input, or `"View"` buttons updates the UI dynamically.

## 11. Output Screenshot Folder Location
```text
EXP 2/images(output)/
```
*(Keep this folder empty until you manually place your real running screenshots there.)*
