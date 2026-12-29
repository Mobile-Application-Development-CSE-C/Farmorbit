import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

import '../models/booking_model.dart';
import '../models/tracking_model.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../services/routing_service.dart';
import '../services/tracking_service.dart';
import 'farm_map_widget.dart';

const Color _trForest = Color(0xFF183D2A);
const Color _trGreen = Color(0xFF245C3A);
const Color _trPaleGreen = Color(0xFFEAF1E7);
const Color _trGold = Color(0xFFE6A83B);

class DeliveryTrackingScreen extends StatefulWidget {
  const DeliveryTrackingScreen({
    super.key,
    required this.booking,
    required this.isOwner,
  });

  final BookingModel booking;
  final bool isOwner;

  @override
  State<DeliveryTrackingScreen> createState() => _DeliveryTrackingScreenState();
}

class _DeliveryTrackingScreenState extends State<DeliveryTrackingScreen> {
  DeliveryTrackingModel? _tracking;
  RouteResult? _route;
  bool _loading = true;
  bool _loadingRoute = false;
  bool _updating = false;
  bool _ownerStreaming = false;
  String? _error;

  Timer? _pollTimer;
  StreamSubscription<GpsReading>? _gpsStream;
  LatLng? _lastRoutedOrigin;
  LatLng? _lastRoutedDest;

  @override
  void initState() {
    super.initState();
    _loadTracking();
    if (!widget.isOwner) {
      // Controlled periodic polling every 5 seconds for live updates (no WebSockets).
      _pollTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => _loadTracking(silent: true),
      );
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _gpsStream?.cancel();
    super.dispose();
  }

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade700 : _trForest,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return 'Never';
    final l = dt.toLocal();
    return '${l.year}-${l.month.toString().padLeft(2, '0')}-${l.day.toString().padLeft(2, '0')} '
        '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}:${l.second.toString().padLeft(2, '0')}';
  }

  Future<void> _loadTracking({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final tracking = await TrackingService.getTracking(widget.booking.id);
      if (!mounted) return;
      setState(() {
        _tracking = tracking;
        _loading = false;
        _error = null;
      });
      await _maybeFetchRoute(tracking);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (!silent) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    }
  }

  Future<void> _maybeFetchRoute(DeliveryTrackingModel t) async {
    final origin = t.currentPoint ?? t.pickupPoint;
    final dest = t.destinationPoint;
    if (origin == null || dest == null) return;
    if (_lastRoutedOrigin != null &&
        _lastRoutedDest != null &&
        _lastRoutedDest == dest &&
        RoutingService.haversineKm(_lastRoutedOrigin!, origin) < 0.05) {
      return;
    }
    if (_loadingRoute) return;
    setState(() => _loadingRoute = true);
    final result = await RoutingService.getDrivingRoute(origin, dest);
    if (!mounted) return;
    setState(() {
      _route = result;
      _lastRoutedOrigin = origin;
      _lastRoutedDest = dest;
      _loadingRoute = false;
    });
  }

  Future<void> _startOwnerSharing() async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Start Live Location Sharing'),
        content: Text(
          'Your ${kIsWeb ? 'browser geolocation' : 'device GPS'} coordinates will be shared with ${widget.booking.farmerName} until you stop sharing or complete delivery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _trForest),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Agree & Share'),
          ),
        ],
      ),
    );
    if (approved != true) return;

    setState(() => _updating = true);
    try {
      final firstReading = await LocationService.getCurrentLocation();
      final updated = await TrackingService.publishLocation(
        widget.booking.id,
        latitude: firstReading.latitude,
        longitude: firstReading.longitude,
        accuracy: firstReading.accuracyMeters,
        sharingActive: true,
      );
      if (!mounted) return;
      setState(() {
        _tracking = updated;
        _ownerStreaming = true;
      });
      await _maybeFetchRoute(updated);

      final stream = await LocationService.getLocationStream();
      await _gpsStream?.cancel();
      _gpsStream = stream.listen(
        (reading) async {
          try {
            final t = await TrackingService.publishLocation(
              widget.booking.id,
              latitude: reading.latitude,
              longitude: reading.longitude,
              accuracy: reading.accuracyMeters,
              sharingActive: true,
            );
            if (!mounted) return;
            setState(() => _tracking = t);
            await _maybeFetchRoute(t);
          } catch (_) {
            // Keep streaming on transient upload error.
          }
        },
        onError: (Object err) {
          if (mounted) {
            setState(() => _ownerStreaming = false);
            _snack('GPS stream error: $err', isError: true);
          }
        },
      );
      _snack('Live machinery location sharing started.');
    } on LocationFailure catch (failure) {
      _snack(failure.message, isError: true);
    } on ApiException catch (error) {
      _snack(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _stopOwnerSharing() async {
    await _gpsStream?.cancel();
    _gpsStream = null;
    setState(() => _updating = true);
    try {
      final updated = await TrackingService.publishLocation(
        widget.booking.id,
        sharingActive: false,
      );
      if (!mounted) return;
      setState(() {
        _tracking = updated;
        _ownerStreaming = false;
      });
      _snack('Live location sharing stopped.');
    } on ApiException catch (error) {
      _snack(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _advanceStatus(String nextStatus) async {
    setState(() => _updating = true);
    try {
      if (nextStatus == 'delivery_completed') {
        await _gpsStream?.cancel();
        _gpsStream = null;
        _ownerStreaming = false;
      }
      final updated = await TrackingService.updateStatus(
        widget.booking.id,
        nextStatus,
      );
      if (!mounted) return;
      setState(() => _tracking = updated);
      _snack('Status updated to ${DeliveryStatusMeta.forKey(nextStatus).label}.');
    } on ApiException catch (error) {
      _snack(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _setFarmerDestination(LatLng point) async {
    try {
      final updated = await TrackingService.setDestination(
        widget.booking.id,
        latitude: point.latitude,
        longitude: point.longitude,
      );
      if (!mounted) return;
      setState(() {
        _tracking = updated;
        _lastRoutedDest = null;
      });
      await _maybeFetchRoute(updated);
      _snack('Delivery destination updated.');
    } on ApiException catch (error) {
      _snack(error.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _tracking;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isOwner ? 'Dispatch & Track' : 'Track Machinery'),
        actions: [
          IconButton(
            tooltip: 'Refresh tracking',
            onPressed: () => _loadTracking(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || t == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _error ?? 'Tracking unavailable.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: () => _loadTracking(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => _loadTracking(),
                  child: ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      _buildHeader(t),
                      const SizedBox(height: 14),
                      if (t.isStale)
                        Card(
                          color: const Color(0xFFFFF3E0),
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: const ListTile(
                            leading: Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.orange,
                            ),
                            title: Text(
                              'Stale Location Warning',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              'No new GPS update received in the last 90 seconds. Last known position is shown.',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      _buildMapSection(t),
                      const SizedBox(height: 14),
                      _buildDistanceCard(t),
                      if (widget.isOwner) ...[
                        const SizedBox(height: 14),
                        _buildOwnerControls(t),
                      ],
                      const SizedBox(height: 14),
                      _buildTimeline(t),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeader(DeliveryTrackingModel t) {
    final meta = t.statusMeta;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [_trForest, _trGreen]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(meta.icon, color: _trGold, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.machineryName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      meta.label,
                      style: const TextStyle(
                        color: _trGold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                backgroundColor: t.sharingActive
                    ? const Color(0xFFDCE9D9)
                    : Colors.white24,
                label: Text(
                  t.sharingActive ? 'LIVE' : 'PAUSED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: t.sharingActive ? _trForest : Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            widget.isOwner
                ? 'Farmer: ${t.farmerName} • Last updated: ${_formatDateTime(t.lastUpdatedAt)}'
                : 'Last updated: ${_formatDateTime(t.lastUpdatedAt)} • Updates via periodic polling (every 5s)',
            style: const TextStyle(color: Color(0xFFD9E9DC), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildMapSection(DeliveryTrackingModel t) {
    final markers = <FarmMapMarker>[
      if (t.pickupPoint != null)
        FarmMapMarker(
          id: 'pickup',
          point: t.pickupPoint!,
          label: 'Machinery Origin',
          type: FarmMarkerType.owner,
        ),
      if (t.destinationPoint != null)
        FarmMapMarker(
          id: 'destination',
          point: t.destinationPoint!,
          label: 'Farm Delivery Destination',
          type: FarmMarkerType.destination,
        ),
      if (t.currentPoint != null)
        FarmMapMarker(
          id: 'current',
          point: t.currentPoint!,
          label: 'Live Machinery Position',
          subtitle: t.sharingActive ? 'Live sharing active' : 'Last known point',
          type: FarmMarkerType.dispatchedMachinery,
        ),
    ];

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE6EBDD)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isOwner
                  ? 'Delivery Route Map'
                  : 'Live Machinery & Destination Map (tap map to move destination)',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: _trForest,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 10),
            FarmMapWidget(
              markers: markers,
              routePolyline: _route?.polyline ?? const [],
              height: 270,
              onTapCoordinate: widget.isOwner ? null : _setFarmerDestination,
              emptyTitle: 'No tracking coordinates yet',
              emptySubtitle: widget.isOwner
                  ? 'Tap "Start Live Location Sharing" below to broadcast your position.'
                  : 'Waiting for owner coordinates or tap your GPS Location screen to save a destination.',
            ),
            if ((t.currentPoint ?? t.pickupPoint) != null &&
                t.destinationPoint != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final url = RoutingService.externalOsmDirectionsUrl(
                    t.currentPoint ?? t.pickupPoint!,
                    t.destinationPoint!,
                  );
                  await Clipboard.setData(ClipboardData(text: url));
                  _snack('OpenStreetMap directions link copied.');
                },
                icon: const Icon(Icons.directions_outlined, size: 17),
                label: const Text('Copy OpenStreetMap Directions Link'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDistanceCard(DeliveryTrackingModel t) {
    final route = _route;
    return Card(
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
            const Text(
              'Distance & ETA',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: _trForest,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _metricBox(
                    'Straight-line (Haversine)',
                    t.straightLineRemainingKm != null
                        ? '${t.straightLineRemainingKm!.toStringAsFixed(2)} km'
                        : 'Unavailable',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _metricBox(
                    'Road Route (OSRM)',
                    _loadingRoute
                        ? 'Loading...'
                        : (route?.isSuccess == true
                            ? '${route!.distanceKm!.toStringAsFixed(2)} km'
                            : 'Unavailable'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _metricBox(
              'Estimated Road ETA (OSRM driving)',
              _loadingRoute
                  ? 'Calculating...'
                  : (route?.isSuccess == true
                      ? route!.formattedDuration
                      : (route?.errorMessage ?? 'Need origin & destination coordinates')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricBox(String label, String value) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _trPaleGreen,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: _trForest,
              ),
            ),
          ],
        ),
      );

  Widget _buildOwnerControls(DeliveryTrackingModel t) {
    final activeShare = _ownerStreaming || t.sharingActive;
    final canShare = t.deliveryStatus != 'delivery_completed';
    return Card(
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
            const Text(
              'Owner Dispatch Controls',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: _trForest,
              ),
            ),
            const SizedBox(height: 10),
            if (canShare)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: activeShare ? Colors.red.shade700 : _trForest,
                  ),
                  onPressed: _updating
                      ? null
                      : (activeShare ? _stopOwnerSharing : _startOwnerSharing),
                  icon: Icon(
                    activeShare ? Icons.stop_circle : Icons.gps_fixed,
                    size: 18,
                  ),
                  label: Text(
                    activeShare
                        ? 'Stop Live Location Sharing'
                        : 'Start Live Location Sharing',
                  ),
                ),
              ),
            if (t.allowedNextStatuses.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Update Delivery Status',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: t.allowedNextStatuses.map((statusKey) {
                  final meta = DeliveryStatusMeta.forKey(statusKey);
                  return OutlinedButton.icon(
                    onPressed: _updating ? null : () => _advanceStatus(statusKey),
                    icon: Icon(meta.icon, size: 17, color: meta.color),
                    label: Text(meta.label),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(DeliveryTrackingModel t) {
    final currentIdx = DeliveryStatusMeta.indexForKey(t.deliveryStatus);
    return Card(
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
            const Text(
              'Delivery Status Timeline',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: _trForest,
              ),
            ),
            const SizedBox(height: 12),
            ...List.generate(DeliveryStatusMeta.steps.length, (i) {
              final step = DeliveryStatusMeta.steps[i];
              final reached = i <= currentIdx;
              final isCurrent = i == currentIdx;
              final historyMatch =
                  t.statusHistory.where((h) => h.status == step.key).lastOrNull;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: reached ? step.color : Colors.grey.shade200,
                        shape: BoxShape.circle,
                        border: isCurrent
                            ? Border.all(color: _trGold, width: 2.5)
                            : null,
                      ),
                      child: Icon(
                        reached ? step.icon : Icons.circle_outlined,
                        size: 15,
                        color: reached ? Colors.white : Colors.black38,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            step.label,
                            style: TextStyle(
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : (reached ? FontWeight.w600 : FontWeight.normal),
                              color: reached ? _trForest : Colors.black45,
                            ),
                          ),
                          if (historyMatch != null)
                            Text(
                              '${_formatDateTime(historyMatch.updatedAt)} • ${historyMatch.note}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
