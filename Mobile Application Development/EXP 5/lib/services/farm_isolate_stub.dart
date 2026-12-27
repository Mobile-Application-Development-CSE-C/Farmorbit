import 'farm_isolate_types.dart';

class PlatformBackgroundProcessor {
  bool get isTrueIsolateSupported => false;

  String get executionModeLabel => 'Synchronous Fallback';

  Future<FarmProcessingResult> run(FarmProcessingInput input) async {
    return runFarmProcessingSync(
      input,
      executionMode: executionModeLabel,
      workerIsolateLabel: 'main-stub',
    );
  }
}
