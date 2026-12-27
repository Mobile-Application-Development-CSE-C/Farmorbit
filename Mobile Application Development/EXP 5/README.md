# Experiment 5 — Multithreading Application (FarmOrbit)

## 1. Experiment Title
Experiment 5 — Implement an Application That Uses Multithreading (**FarmOrbit**)

## 2. Aim
To extend the existing **FarmOrbit** agricultural machinery rental application (copied independently from EXP 4) with a working **multithreading** feature using **Dart Isolates** (`Isolate.run()`) to process large batches of farm machinery and booking records off the main UI thread while keeping the user interface responsive.

## 3. Description of Multithreading in Flutter
Flutter executes UI rendering, animations, and user events on the **main isolate** (single thread). Running heavy CPU-bound computations directly on the main isolate causes frame drops and UI freezes ("jank").

Dart achieves true multithreading via **Isolates** — independent execution units with their own memory heap and event loop that communicate strictly by message passing.

## 4. Dart Isolate Implementation Details
EXP 5 implements a clean, cross-platform **Background Farm Data Processing** module:

| File | Purpose |
|---|---|
| `lib/services/farm_isolate_types.dart` | Immutable isolate-safe payloads (`FarmMachinerySnapshot`, `FarmBookingSnapshot`, `FarmProcessingInput`, `CategorySummary`, `FarmProcessingResult`) and pure aggregation function (`runFarmProcessingSync`). |
| `lib/services/farm_isolate_io.dart` | **Native (Android / iOS / Desktop / Dart VM)**: runs `runFarmProcessingSync` on a genuine separate worker thread via **`Isolate.run()`** and reports `Isolate.current.debugName`. |
| `lib/services/farm_isolate_web.dart` | **Flutter Web (Chrome)**: browsers do not expose `dart:isolate`, so work is split into chunks of `2,500` records yielding back to the event loop (`Future.delayed(Duration.zero)`) so the UI remains responsive without crashing. |
| `lib/services/farm_isolate_stub.dart` | Safe fallback stub. |
| `lib/services/background_processor.dart` | Conditional-import facade (`BackgroundProcessor.processFarmData(...)`). |
| `lib/screens/background_processing_panel.dart` | FarmOrbit green-and-cream UI screen (`Background Processing`) accessible from both Farmer and Owner navigation drawers. |

### Key Code (`lib/services/farm_isolate_io.dart`)
```dart
Future<FarmProcessingResult> run(FarmProcessingInput input) async {
  final mode = executionModeLabel;
  return Isolate.run<FarmProcessingResult>(() {
    final workerName = Isolate.current.debugName ?? 'worker-isolate';
    return runFarmProcessingSync(
      input,
      executionMode: mode,
      workerIsolateLabel: workerName,
    );
  });
}
```

### Computational Operations Performed
- Combines live MongoDB machinery & booking records (optional toggle) with generated records (`10,000`, `50,000`, or `100,000` records).
- Computes total booking revenue & average booking cost.
- Tallies booking counts across statuses (`confirmed`, `completed`, `pending`, `rejected`, `cancelled`).
- Categorises machinery availability (`available` vs `unavailable`).
- Generates category-wise summaries (`Tractor`, `Harvester`, `Tillage`, `Spraying`, `Other`) and highlights the top-earning category.
- Includes an interactive **UI Responsiveness Check** counter button that continues responding while processing runs.

## 5. Files Created & Modified in EXP 5
**Created**
- `lib/services/farm_isolate_types.dart`
- `lib/services/farm_isolate_io.dart`
- `lib/services/farm_isolate_web.dart`
- `lib/services/farm_isolate_stub.dart`
- `lib/services/background_processor.dart`
- `lib/screens/background_processing_panel.dart`

**Modified**
- `lib/main.dart` — added **`Background Processing`** drawer entry (`Icons.memory_rounded`) in both Farmer and Owner dashboards, passing live machinery & bookings into `BackgroundProcessingPanel`.
- `test/widget_test.dart` — added real `Isolate.run()` unit test and `BackgroundProcessingPanel` widget test.
- `README.md` — updated for Experiment 5.

## 6. Steps to Run Backend & Frontend (PowerShell)

**Terminal 1 — Start EXP 5 Backend (`FarmOrbitMAD`, port `5001`):**
```powershell
cd "D:\MADFLUTTER\Mobile Application Development\EXP 5\backend"
npm install
npm start
```
Verify health:
```powershell
Invoke-RestMethod http://localhost:5001/api/health
```

**Terminal 2 — Run EXP 5 Flutter App:**
```powershell
cd "D:\MADFLUTTER\Mobile Application Development\EXP 5"
flutter pub get

# Chrome (Web fallback with chunked async processing)
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5001/api

# Android device/emulator (runs true separate Dart Isolate via Isolate.run())
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5001/api
```

**Verification Commands:**
```powershell
flutter analyze
flutter test
flutter build web --no-tree-shake-icons
```

## 7. Expected Output
1. All existing FarmOrbit features work unchanged (Landing, Login/Register, Farmer & Owner dashboards, Machinery CRUD, Bookings, Notifications, Profile, Cost Estimator, Smart Recommendation).
2. Opening **Background Processing** from either Farmer or Owner drawer shows the task configuration, batch size chips (`10k`, `50k`, `100k`), live DB toggle, execution mode indicator, and UI responsiveness tap counter.
3. Clicking **Start Background Processing** processes the selected batch in a background Isolate (native) or chunked async loop (web), keeping the UI responsive, and displays records processed, elapsed time (`ms`), worker label, total revenue, availability/status breakdowns, and category-wise summary cards.

## 8. Testing Results
See automated test execution report:
- `flutter pub get`: PASS
- `flutter analyze`: PASS (`No issues found!`)
- `flutter test`: PASS (includes real Dart VM `Isolate.run()` test over `10,000` records)
- `flutter build web --no-tree-shake-icons`: PASS
- Backend syntax & `FarmOrbitMAD` connectivity: PASS (`port 5001`)

## 9. Output Screenshot Folder
Save actual output screenshots manually inside:
```text
EXP 5/images(output)/
```
*(Kept empty — no `.gitkeep`.)*

## 10. Security Notes
Do not expose or commit `backend/.env`, MongoDB URIs, passwords, or JWT secrets.
