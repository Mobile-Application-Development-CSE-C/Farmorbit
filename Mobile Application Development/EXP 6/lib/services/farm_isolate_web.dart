import 'dart:math' as math;

import 'farm_isolate_types.dart';

/// Web implementation (Chrome / JS / Wasm):
/// Browsers do not support `dart:isolate`, so work is split into small chunks
/// that yield back to the browser event loop via `Future.delayed(Duration.zero)`
/// to keep animations, scrolling, and taps responsive.
class PlatformBackgroundProcessor {
  bool get isTrueIsolateSupported => false;

  String get executionModeLabel =>
      'Chunked Async Processing (Web Fallback — Browsers lack Dart Isolates)';

  Future<FarmProcessingResult> run(FarmProcessingInput input) async {
    if (input.totalRecords < 0) {
      throw ArgumentError('Record count cannot be negative.');
    }
    const chunkSize = 2500;
    final watch = Stopwatch()..start();
    final acc = FarmAggregationAccumulator()..addLive(input);
    final liveCount = input.liveMachinery.length + input.liveBookings.length;
    final syntheticCount =
        math.max(0, input.totalRecords - input.liveMachinery.length);
    final rng = math.Random(42);

    for (var start = 0; start < syntheticCount; start += chunkSize) {
      final end = math.min(start + chunkSize, syntheticCount);
      acc.processRange(start, end, rng);
      // Yield back to the UI event loop so frames stay smooth on Web.
      await Future<void>.delayed(Duration.zero);
    }

    watch.stop();
    return acc.finalize(
      liveRecordsIncluded: liveCount,
      elapsedMilliseconds: watch.elapsedMilliseconds,
      executionMode: executionModeLabel,
      workerIsolateLabel: 'web-chunked-event-loop',
    );
  }
}
