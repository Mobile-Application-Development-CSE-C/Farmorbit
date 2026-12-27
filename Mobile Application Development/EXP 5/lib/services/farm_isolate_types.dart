import 'dart:math' as math;

/// Plain immutable machinery snapshot safe to pass across Dart Isolate boundaries.
class FarmMachinerySnapshot {
  const FarmMachinerySnapshot({
    required this.category,
    required this.pricePerDay,
    required this.availability,
  });

  final String category;
  final double pricePerDay;
  final bool availability;
}

/// Plain immutable booking snapshot safe to pass across Dart Isolate boundaries.
class FarmBookingSnapshot {
  const FarmBookingSnapshot({
    required this.category,
    required this.totalCost,
    required this.status,
  });

  final String category;
  final double totalCost;
  final String status;
}

/// Input payload sent from the main UI Isolate to the worker Isolate.
class FarmProcessingInput {
  const FarmProcessingInput({
    required this.totalRecords,
    this.liveMachinery = const [],
    this.liveBookings = const [],
  });

  final int totalRecords;
  final List<FarmMachinerySnapshot> liveMachinery;
  final List<FarmBookingSnapshot> liveBookings;
}

class CategorySummary {
  const CategorySummary({
    required this.category,
    required this.machineCount,
    required this.availableCount,
    required this.bookingCount,
    required this.revenue,
    required this.avgDailyRate,
  });

  final String category;
  final int machineCount;
  final int availableCount;
  final int bookingCount;
  final double revenue;
  final double avgDailyRate;

  double get availabilityPercent =>
      machineCount == 0 ? 0 : (availableCount / machineCount) * 100;
}

/// Aggregated result returned from the worker Isolate back to the UI Isolate.
class FarmProcessingResult {
  const FarmProcessingResult({
    required this.totalRecordsProcessed,
    required this.totalMachineryRecords,
    required this.totalBookingRecords,
    required this.liveRecordsIncluded,
    required this.availableMachineryCount,
    required this.unavailableMachineryCount,
    required this.totalBookingRevenue,
    required this.averageBookingCost,
    required this.confirmedCount,
    required this.completedCount,
    required this.pendingCount,
    required this.rejectedCount,
    required this.cancelledCount,
    required this.topCategory,
    required this.topCategoryRevenue,
    required this.categorySummaries,
    required this.elapsedMilliseconds,
    required this.executionMode,
    required this.workerIsolateLabel,
    required this.checksum,
  });

  final int totalRecordsProcessed;
  final int totalMachineryRecords;
  final int totalBookingRecords;
  final int liveRecordsIncluded;
  final int availableMachineryCount;
  final int unavailableMachineryCount;
  final double totalBookingRevenue;
  final double averageBookingCost;
  final int confirmedCount;
  final int completedCount;
  final int pendingCount;
  final int rejectedCount;
  final int cancelledCount;
  final String topCategory;
  final double topCategoryRevenue;
  final List<CategorySummary> categorySummaries;
  final int elapsedMilliseconds;
  final String executionMode;
  final String workerIsolateLabel;
  final double checksum;
}

const List<String> kFarmCategories = [
  'Tractor',
  'Harvester',
  'Tillage',
  'Spraying',
  'Other',
];

const List<String> kBookingStatuses = [
  'confirmed',
  'completed',
  'pending',
  'rejected',
  'cancelled',
];

class FarmAggregationAccumulator {
  final Map<String, int> machineCounts = {};
  final Map<String, int> availableCounts = {};
  final Map<String, double> rateSums = {};
  final Map<String, int> bookingCounts = {};
  final Map<String, double> revenueByCategory = {};

  int totalMachinery = 0;
  int totalBookings = 0;
  int availableMachinery = 0;
  int unavailableMachinery = 0;
  double totalRevenue = 0;
  double totalAllBookingAmounts = 0;
  int confirmed = 0;
  int completed = 0;
  int pending = 0;
  int rejected = 0;
  int cancelled = 0;
  double checksum = 0;

  void addLive(FarmProcessingInput input) {
    for (final m in input.liveMachinery) {
      final cat = _normalizeCategory(m.category);
      totalMachinery++;
      machineCounts[cat] = (machineCounts[cat] ?? 0) + 1;
      rateSums[cat] = (rateSums[cat] ?? 0) + m.pricePerDay;
      if (m.availability) {
        availableMachinery++;
        availableCounts[cat] = (availableCounts[cat] ?? 0) + 1;
      } else {
        unavailableMachinery++;
      }
    }

    for (final b in input.liveBookings) {
      final cat = _normalizeCategory(b.category);
      totalBookings++;
      bookingCounts[cat] = (bookingCounts[cat] ?? 0) + 1;
      totalAllBookingAmounts += b.totalCost;
      _tallyStatus(b.status, cat, b.totalCost);
    }
  }

  /// Processes indices [startIndex, endIndex) of generated farm records.
  /// Includes deterministic CPU math so background execution is genuinely measurable.
  void processRange(int startIndex, int endIndex, math.Random rng) {
    for (var i = startIndex; i < endIndex; i++) {
      final cat = kFarmCategories[i % kFarmCategories.length];
      final baseRate = switch (cat) {
        'Tractor' => 1200.0,
        'Harvester' => 2400.0,
        'Tillage' => 750.0,
        'Spraying' => 550.0,
        _ => 900.0,
      };
      final seasonalFactor = 0.9 + (math.sin(i * 0.017) + 1.0) * 0.15;
      final dailyRate = baseRate * seasonalFactor + rng.nextInt(250);
      final available = (i % 5 != 0) && rng.nextDouble() > 0.18;

      totalMachinery++;
      machineCounts[cat] = (machineCounts[cat] ?? 0) + 1;
      rateSums[cat] = (rateSums[cat] ?? 0) + dailyRate;
      if (available) {
        availableMachinery++;
        availableCounts[cat] = (availableCounts[cat] ?? 0) + 1;
      } else {
        unavailableMachinery++;
      }

      final days = 1 + (i % 6);
      final bookingCost = dailyRate * days;
      final status = kBookingStatuses[(i + rng.nextInt(3)) % kBookingStatuses.length];

      totalBookings++;
      bookingCounts[cat] = (bookingCounts[cat] ?? 0) + 1;
      totalAllBookingAmounts += bookingCost;
      _tallyStatus(status, cat, bookingCost);

      // Lightweight numerical aggregation simulating utilization scoring.
      checksum += math.sqrt(dailyRate * days) * 0.001;
    }
  }

  void _tallyStatus(String status, String cat, double cost) {
    switch (status) {
      case 'confirmed':
        confirmed++;
        totalRevenue += cost;
        revenueByCategory[cat] = (revenueByCategory[cat] ?? 0) + cost;
        break;
      case 'completed':
        completed++;
        totalRevenue += cost;
        revenueByCategory[cat] = (revenueByCategory[cat] ?? 0) + cost;
        break;
      case 'pending':
        pending++;
        break;
      case 'rejected':
        rejected++;
        break;
      default:
        cancelled++;
    }
  }

  String _normalizeCategory(String raw) {
    final lower = raw.toLowerCase();
    for (final cat in kFarmCategories) {
      if (lower.contains(cat.toLowerCase())) return cat;
    }
    return 'Other';
  }

  FarmProcessingResult finalize({
    required int liveRecordsIncluded,
    required int elapsedMilliseconds,
    required String executionMode,
    required String workerIsolateLabel,
  }) {
    String topCat = 'None';
    double topRev = -1;
    final summaries = <CategorySummary>[];
    for (final cat in kFarmCategories) {
      final mc = machineCounts[cat] ?? 0;
      final ac = availableCounts[cat] ?? 0;
      final bc = bookingCounts[cat] ?? 0;
      final rev = revenueByCategory[cat] ?? 0;
      final avgRate = mc == 0 ? 0.0 : (rateSums[cat] ?? 0) / mc;
      if (rev > topRev) {
        topRev = rev;
        topCat = cat;
      }
      summaries.add(
        CategorySummary(
          category: cat,
          machineCount: mc,
          availableCount: ac,
          bookingCount: bc,
          revenue: rev,
          avgDailyRate: avgRate,
        ),
      );
    }

    return FarmProcessingResult(
      totalRecordsProcessed: totalMachinery,
      totalMachineryRecords: totalMachinery,
      totalBookingRecords: totalBookings,
      liveRecordsIncluded: liveRecordsIncluded,
      availableMachineryCount: availableMachinery,
      unavailableMachineryCount: unavailableMachinery,
      totalBookingRevenue: totalRevenue,
      averageBookingCost:
          totalBookings == 0 ? 0 : totalAllBookingAmounts / totalBookings,
      confirmedCount: confirmed,
      completedCount: completed,
      pendingCount: pending,
      rejectedCount: rejected,
      cancelledCount: cancelled,
      topCategory: topCat,
      topCategoryRevenue: topRev < 0 ? 0 : topRev,
      categorySummaries: summaries,
      elapsedMilliseconds: elapsedMilliseconds,
      executionMode: executionMode,
      workerIsolateLabel: workerIsolateLabel,
      checksum: checksum,
    );
  }
}

/// Top-level pure worker function executed directly inside `Isolate.run()`.
FarmProcessingResult runFarmProcessingSync(
  FarmProcessingInput input, {
  required String executionMode,
  required String workerIsolateLabel,
}) {
  if (input.totalRecords < 0) {
    throw ArgumentError('Record count cannot be negative.');
  }
  final watch = Stopwatch()..start();
  final acc = FarmAggregationAccumulator()..addLive(input);
  final liveCount = input.liveMachinery.length + input.liveBookings.length;
  final syntheticCount = math.max(0, input.totalRecords - input.liveMachinery.length);
  acc.processRange(0, syntheticCount, math.Random(42));
  watch.stop();
  return acc.finalize(
    liveRecordsIncluded: liveCount,
    elapsedMilliseconds: watch.elapsedMilliseconds,
    executionMode: executionMode,
    workerIsolateLabel: workerIsolateLabel,
  );
}
