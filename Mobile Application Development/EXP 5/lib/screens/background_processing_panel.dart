import 'package:flutter/material.dart';

import '../models/booking_model.dart';
import '../models/machinery_model.dart';
import '../services/background_processor.dart';

const Color _forest = Color(0xFF183D2A);
const Color _green = Color(0xFF245C3A);
const Color _paleGreen = Color(0xFFEAF1E7);
const Color _gold = Color(0xFFE6A83B);

class BackgroundProcessingPanel extends StatefulWidget {
  const BackgroundProcessingPanel({
    super.key,
    required this.liveMachinery,
    required this.liveBookings,
  });

  final List<MachineryModel> liveMachinery;
  final List<BookingModel> liveBookings;

  @override
  State<BackgroundProcessingPanel> createState() =>
      _BackgroundProcessingPanelState();
}

class _BackgroundProcessingPanelState extends State<BackgroundProcessingPanel> {
  static const List<int> _batchOptions = [10000, 50000, 100000];

  int _selectedBatch = 50000;
  bool _includeLiveRecords = true;
  bool _isProcessing = false;
  int _uiTapCounter = 0;
  int _runCount = 0;
  String? _error;
  FarmProcessingResult? _result;

  Future<void> _startProcessing() async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _error = null;
    });

    final input = FarmProcessingInput(
      totalRecords: _selectedBatch,
      liveMachinery: _includeLiveRecords
          ? widget.liveMachinery
              .map(
                (m) => FarmMachinerySnapshot(
                  category: m.category,
                  pricePerDay: m.pricePerDay,
                  availability: m.availability,
                ),
              )
              .toList()
          : const [],
      liveBookings: _includeLiveRecords
          ? widget.liveBookings
              .map(
                (b) => FarmBookingSnapshot(
                  category: b.machineryCategory,
                  totalCost: b.totalCost,
                  status: b.status,
                ),
              )
              .toList()
          : const [],
    );

    try {
      final result = await BackgroundProcessor.processFarmData(input);
      if (!mounted) return;
      setState(() {
        _result = result;
        _runCount++;
        _isProcessing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Processed ${result.totalRecordsProcessed} farm records in ${result.elapsedMilliseconds} ms.',
          ),
          backgroundColor: _forest,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Background processing failed: $error';
        _isProcessing = false;
      });
    }
  }

  String _formatBatch(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(0)}k';
    return '$count';
  }

  String _formatCurrency(double amount) {
    if (amount >= 10000000) {
      return '₹${(amount / 10000000).toStringAsFixed(2)} Cr';
    }
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(2)} L';
    }
    return '₹${amount.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final statusLabel = _isProcessing
        ? 'PROCESSING'
        : (_error != null
            ? 'ERROR'
            : (_result != null ? 'COMPLETED' : 'IDLE'));
    final statusColor = _isProcessing
        ? Colors.orange.shade800
        : (_error != null
            ? Colors.red.shade700
            : (_result != null ? _green : Colors.blueGrey));

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // Header card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_forest, _green]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.memory_rounded, color: _gold, size: 32),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Background Farm Data Processing',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Processes large batches of machinery and booking records away from the main UI thread so FarmOrbit stays responsive.',
                style: TextStyle(color: Color(0xFFD9E9DC), height: 1.4),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      BackgroundProcessor.isTrueIsolateSupported
                          ? Icons.check_circle_outline
                          : Icons.info_outline,
                      color: _gold,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        BackgroundProcessor.executionModeLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Control card
        Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE6EBDD)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Task Configuration',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: _forest,
                      ),
                    ),
                    Chip(
                      backgroundColor: _paleGreen,
                      label: Text(
                        statusLabel,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Records to process:',
                  style: TextStyle(fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _batchOptions.map((count) {
                    return ChoiceChip(
                      label: Text('${_formatBatch(count)} records'),
                      selected: _selectedBatch == count,
                      selectedColor: const Color(0xFFDCE9D9),
                      onSelected: _isProcessing
                          ? null
                          : (_) => setState(() => _selectedBatch = count),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: _green,
                  title: const Text(
                    'Include live MongoDB records in batch',
                    style: TextStyle(fontSize: 13),
                  ),
                  subtitle: Text(
                    '${widget.liveMachinery.length} machine(s) & ${widget.liveBookings.length} booking(s) currently loaded',
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                  value: _includeLiveRecords,
                  onChanged: _isProcessing
                      ? null
                      : (v) => setState(() => _includeLiveRecords = v),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: _forest),
                    onPressed: _isProcessing ? null : _startProcessing,
                    icon: _isProcessing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      _isProcessing
                          ? 'Processing in Background...'
                          : (_runCount == 0
                              ? 'Start Background Processing'
                              : 'Run Processing Again'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // UI Responsiveness probe card
        Card(
          color: _paleGreen,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.touch_app_outlined, color: _green, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'UI Responsiveness Check',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _forest,
                        ),
                      ),
                      Text(
                        'Tap count: $_uiTapCounter (keeps working while data processes)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () => setState(() => _uiTapCounter++),
                  child: const Text('Tap Test'),
                ),
              ],
            ),
          ),
        ),

        if (_error != null) ...[
          const SizedBox(height: 12),
          Card(
            color: const Color(0xFFFCE8E6),
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                _error!,
                style: TextStyle(color: Colors.red.shade800),
              ),
            ),
          ),
        ],

        if (_result != null) ...[
          const SizedBox(height: 16),
          _buildResultSection(_result!),
        ],
      ],
    );
  }

  Widget _buildResultSection(FarmProcessingResult r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Processed Summary (Run #$_runCount)',
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: _forest,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _metricCard(
                'Records Processed',
                '${r.totalRecordsProcessed}',
                '${r.liveRecordsIncluded} live DB record(s)',
                Icons.dataset_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricCard(
                'Execution Time',
                '${r.elapsedMilliseconds} ms',
                'Worker: ${r.workerIsolateLabel}',
                Icons.speed_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _metricCard(
                'Total Booking Revenue',
                _formatCurrency(r.totalBookingRevenue),
                'Avg: ₹${r.averageBookingCost.toStringAsFixed(0)} / booking',
                Icons.currency_rupee,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricCard(
                'Top Category',
                r.topCategory,
                _formatCurrency(r.topCategoryRevenue),
                Icons.star_outline_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE6EBDD)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Machinery Availability Breakdown',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _forest,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Chip(
                      backgroundColor: _paleGreen,
                      label: Text('Available: ${r.availableMachineryCount}'),
                    ),
                    Chip(
                      backgroundColor: Colors.orange.shade100,
                      label: Text('Unavailable: ${r.unavailableMachineryCount}'),
                    ),
                  ],
                ),
                const Divider(height: 22),
                const Text(
                  'Booking Status Breakdown',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _forest,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Chip(label: Text('Confirmed: ${r.confirmedCount}')),
                    Chip(label: Text('Completed: ${r.completedCount}')),
                    Chip(label: Text('Pending: ${r.pendingCount}')),
                    Chip(label: Text('Rejected: ${r.rejectedCount}')),
                    Chip(label: Text('Cancelled: ${r.cancelledCount}')),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Category-wise Summary',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: _forest,
          ),
        ),
        const SizedBox(height: 8),
        ...r.categorySummaries.map(
          (cat) => Card(
            color: Colors.white,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Color(0xFFE6EBDD)),
            ),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: _paleGreen,
                child: Icon(Icons.agriculture, color: _green, size: 20),
              ),
              title: Text(
                cat.category,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _forest,
                ),
              ),
              subtitle: Text(
                '${cat.machineCount} machines (${cat.availabilityPercent.toStringAsFixed(0)}% available) • Avg ₹${cat.avgDailyRate.toStringAsFixed(0)}/day',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: Text(
                _formatCurrency(cat.revenue),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _green,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _metricCard(
    String title,
    String value,
    String subtitle,
    IconData icon,
  ) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE6EBDD)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: _green, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _forest,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: Colors.black54),
            ),
          ],
        ),
      );
}
