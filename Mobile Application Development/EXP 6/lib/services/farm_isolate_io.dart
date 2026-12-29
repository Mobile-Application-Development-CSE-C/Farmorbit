import 'dart:isolate';

import 'farm_isolate_types.dart';

/// Native implementation (Android / iOS / Desktop / Dart VM):
/// Executes the heavy farm data computation in a genuine separate Dart Isolate
/// via `Isolate.run()`, keeping the main UI isolate fully responsive.
class PlatformBackgroundProcessor {
  bool get isTrueIsolateSupported => true;

  String get executionModeLabel => 'Dart Isolate (Isolate.run — Separate Thread)';

  Future<FarmProcessingResult> run(FarmProcessingInput input) async {
    final mode = executionModeLabel;
    // Isolate.run spawns a short-lived worker isolate, runs the computation,
    // sends the aggregated FarmProcessingResult back, and cleanly terminates it.
    return Isolate.run<FarmProcessingResult>(() {
      final workerName = Isolate.current.debugName ?? 'worker-isolate';
      return runFarmProcessingSync(
        input,
        executionMode: mode,
        workerIsolateLabel: workerName,
      );
    });
  }
}
