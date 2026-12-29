import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

const Color _mapForest = Color(0xFF183D2A);
const Color _mapGreen = Color(0xFF245C3A);
const Color _mapPaleGreen = Color(0xFFEAF1E7);
const Color _mapGold = Color(0xFFE6A83B);

enum FarmMarkerType {
  farmer,
  owner,
  availableMachinery,
  dispatchedMachinery,
  destination,
}

class FarmMapMarker {
  const FarmMapMarker({
    required this.id,
    required this.point,
    required this.label,
    required this.type,
    this.subtitle,
    this.onTap,
  });

  final String id;
  final LatLng point;
  final String label;
  final String? subtitle;
  final FarmMarkerType type;
  final VoidCallback? onTap;

  Color get color {
    switch (type) {
      case FarmMarkerType.farmer:
        return const Color(0xFF1E6F9F);
      case FarmMarkerType.owner:
        return _mapForest;
      case FarmMarkerType.availableMachinery:
        return _mapGreen;
      case FarmMarkerType.dispatchedMachinery:
        return const Color(0xFFC5851E);
      case FarmMarkerType.destination:
        return const Color(0xFFB83B2A);
    }
  }

  IconData get icon {
    switch (type) {
      case FarmMarkerType.farmer:
        return Icons.person_pin_circle;
      case FarmMarkerType.owner:
        return Icons.store_mall_directory;
      case FarmMarkerType.availableMachinery:
        return Icons.agriculture;
      case FarmMarkerType.dispatchedMachinery:
        return Icons.local_shipping;
      case FarmMarkerType.destination:
        return Icons.flag_rounded;
    }
  }
}

class FarmMapWidget extends StatefulWidget {
  const FarmMapWidget({
    super.key,
    required this.markers,
    this.routePolyline = const [],
    this.height = 290,
    this.initialZoom = 13,
    this.onTapCoordinate,
    this.showLegend = true,
    this.emptyTitle = 'No GPS coordinates yet',
    this.emptySubtitle =
        'Retrieve your current location or enter coordinates to preview on OpenStreetMap.',
    this.selectedPoint,
  });

  final List<FarmMapMarker> markers;
  final List<LatLng> routePolyline;
  final double height;
  final double initialZoom;
  final ValueChanged<LatLng>? onTapCoordinate;
  final bool showLegend;
  final String emptyTitle;
  final String emptySubtitle;
  final LatLng? selectedPoint;

  @override
  State<FarmMapWidget> createState() => _FarmMapWidgetState();
}

class _FarmMapWidgetState extends State<FarmMapWidget> {
  final MapController _controller = MapController();
  bool _tileLoadError = false;
  double _zoom = 13;

  @override
  void initState() {
    super.initState();
    _zoom = widget.initialZoom;
  }

  @override
  void didUpdateWidget(covariant FarmMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedPoint != widget.selectedPoint &&
        widget.selectedPoint != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          _controller.move(widget.selectedPoint!, _zoom);
        } catch (_) {
          // Map not mounted yet.
        }
      });
    }
  }

  LatLng? get _initialCenter {
    if (widget.selectedPoint != null) return widget.selectedPoint;
    if (widget.markers.isNotEmpty) return widget.markers.first.point;
    if (widget.routePolyline.isNotEmpty) return widget.routePolyline.first;
    return null;
  }

  void _recenter() {
    final points = <LatLng>[
      ...widget.markers.map((m) => m.point),
      ...widget.routePolyline,
    ];
    if (points.isEmpty) return;
    try {
      if (points.length == 1) {
        _controller.move(points.first, widget.initialZoom);
        return;
      }
      final bounds = LatLngBounds.fromPoints(points);
      _controller.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(42),
          maxZoom: 16,
        ),
      );
    } catch (_) {
      // Ignore if controller not yet attached.
    }
  }

  void _adjustZoom(double delta) {
    final center = _initialCenter;
    if (center == null) return;
    try {
      final currentZoom = _controller.camera.zoom;
      final nextZoom = (currentZoom + delta).clamp(3.0, 19.0);
      _controller.move(_controller.camera.center, nextZoom);
      setState(() => _zoom = nextZoom);
    } catch (_) {
      // Ignore if controller not yet attached.
    }
  }

  @override
  Widget build(BuildContext context) {
    final center = _initialCenter;
    if (center == null) {
      return Container(
        height: widget.height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _mapPaleGreen,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD5DFCF)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.map_outlined, size: 42, color: _mapGreen),
            const SizedBox(height: 10),
            Text(
              widget.emptyTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: _mapForest,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.emptySubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
      );
    }

    final activeTypes = widget.markers.map((m) => m.type).toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: widget.height,
            width: double.infinity,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _controller,
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: widget.initialZoom,
                    minZoom: 3,
                    maxZoom: 19,
                    onTap: widget.onTapCoordinate == null
                        ? null
                        : (_, latLng) => widget.onTapCoordinate!(latLng),
                    onPositionChanged: (pos, _) {
                      _zoom = pos.zoom;
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.farmorbit',
                      errorTileCallback: (tile, error, stackTrace) {
                        if (!_tileLoadError && mounted) {
                          setState(() => _tileLoadError = true);
                        }
                      },
                    ),
                    if (widget.routePolyline.length >= 2)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: widget.routePolyline,
                            color: _mapForest,
                            strokeWidth: 4.5,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: widget.markers.map((m) {
                        return Marker(
                          point: m.point,
                          width: 44,
                          height: 44,
                          child: GestureDetector(
                            onTap: m.onTap,
                            child: Tooltip(
                              message: m.subtitle == null
                                  ? m.label
                                  : '${m.label}\n${m.subtitle}',
                              child: Container(
                                decoration: BoxDecoration(
                                  color: m.color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.25),
                                      blurRadius: 5,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  m.icon,
                                  color: m.type ==
                                          FarmMarkerType.dispatchedMachinery
                                      ? _mapForest
                                      : Colors.white,
                                  size: 21,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    SimpleAttributionLayer.singleLink(
                      text: '© OpenStreetMap contributors',
                    ),
                  ],
                ),
                // Zoom & Recenter controls
                Positioned(
                  right: 10,
                  top: 10,
                  child: Column(
                    children: [
                      _mapBtn(
                        icon: Icons.add,
                        tooltip: 'Zoom in',
                        onTap: () => _adjustZoom(1),
                      ),
                      const SizedBox(height: 6),
                      _mapBtn(
                        icon: Icons.remove,
                        tooltip: 'Zoom out',
                        onTap: () => _adjustZoom(-1),
                      ),
                      const SizedBox(height: 6),
                      _mapBtn(
                        icon: Icons.center_focus_strong,
                        tooltip: 'Fit markers',
                        onTap: _recenter,
                      ),
                    ],
                  ),
                ),
                if (widget.onTapCoordinate != null)
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: _mapForest.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.touch_app, color: _mapGold, size: 14),
                          SizedBox(width: 5),
                          Text(
                            'Tap map to set point',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_tileLoadError)
                  Positioned(
                    left: 10,
                    bottom: 28,
                    right: 60,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.shade300),
                      ),
                      child: const Text(
                        'Map tiles unavailable (offline or blocked). Coordinates remain active.',
                        style: TextStyle(fontSize: 11, color: Colors.black87),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (widget.showLegend && activeTypes.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: activeTypes.map((type) => _legendItem(type)).toList(),
          ),
        ],
      ],
    );
  }

  Widget _mapBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) =>
      Material(
        color: Colors.white.withValues(alpha: 0.94),
        elevation: 2,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Tooltip(
            message: tooltip,
            child: SizedBox(
              width: 34,
              height: 34,
              child: Icon(icon, size: 18, color: _mapForest),
            ),
          ),
        ),
      );

  Widget _legendItem(FarmMarkerType type) {
    final sample = FarmMapMarker(
      id: '',
      point: const LatLng(0, 0),
      label: '',
      type: type,
    );
    final label = switch (type) {
      FarmMarkerType.farmer => 'Farmer',
      FarmMarkerType.owner => 'Owner',
      FarmMarkerType.availableMachinery => 'Machinery',
      FarmMarkerType.dispatchedMachinery => 'Dispatched',
      FarmMarkerType.destination => 'Destination',
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: sample.color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.black87),
        ),
      ],
    );
  }
}
