import 'farm_isolate_stub.dart'
    if (dart.library.io) 'farm_isolate_io.dart'
    if (dart.library.js_interop) 'farm_isolate_web.dart';
import 'farm_isolate_types.dart';

export 'farm_isolate_types.dart';

/// Unified entry point for FarmOrbit background multithreaded computation.
///
/// - On **Android / iOS / Desktop / Dart VM**: executes on a real separate
///   worker thread using `Isolate.run()`.
/// - On **Flutter Web (Chrome)**: gracefully uses chunked async yielding so the
///   browser UI stays responsive (since browsers do not support `dart:isolate`).
class BackgroundProcessor {
  static final PlatformBackgroundProcessor _platform =
      PlatformBackgroundProcessor();

  static bool get isTrueIsolateSupported => _platform.isTrueIsolateSupported;

  static String get executionModeLabel => _platform.executionModeLabel;

  static Future<FarmProcessingResult> processFarmData(
    FarmProcessingInput input,
  ) =>
      _platform.run(input);
}
