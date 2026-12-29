import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../models/machinery_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../services/machinery_service.dart';
import 'farm_map_widget.dart';

const Color _nbForest = Color(0xFF183D2A);
const Color _nbGreen = Color(0xFF245C3A);
const Color _nbPaleGreen = Color(0xFFEAF1E7);
const Color _nbGold = Color(0xFFE6A83B);

class NearbyMachineryPanel extends StatefulWidget {
  const NearbyMachineryPanel({
    super.key,
    required this.onSelectMachine,
  });

  final Future<void> Function(MachineryModel machine) onSelectMachine;

  @override
  State<NearbyMachineryPanel> createState() => _NearbyMachineryPanelState();
}

class _NearbyMachineryPanelState extends State<NearbyMachineryPanel> {
  static const List<({String label, double? maxKm})> _radiusOptions = [
    (label: 'Within 5 km', maxKm: 5),
    (label: 'Within 10 km', maxKm: 10),
    (label: 'Within 25 km', maxKm: 25),
    (label: 'Within 50 km', maxKm: 50),
    (label: 'All Available', maxKm: null),
  ];

  LatLng? _farmerOrigin;
  double? _selectedMaxKm;
  bool _showMap = true;
  bool _loadingGps = false;
  bool _loadingList = false;
  String? _error;
  List<MachineryModel> _items = [];
  LatLng? _focusPoint;

  @override
  void initState() {
    super.initState();
    final saved = AuthService.currentUser?.locationCoords;
    if (saved != null && saved.isValid) {
      _farmerOrigin = LatLng(saved.latitude!, saved.longitude!);
    }
    _fetchNearby();
  }

  Future<void> _acquireGps() async {
    if (_loadingGps) return;
    setState(() {
      _loadingGps = true;
      _error = null;
    });
    try {
      final reading = await LocationService.getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _farmerOrigin = LatLng(reading.latitude, reading.longitude);
        _focusPoint = _farmerOrigin;
      });
      await _fetchNearby();
    } on LocationFailure catch (failure) {
      if (!mounted) return;
      setState(() => _error = failure.message);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Could not read current location: $error');
    } finally {
      if (mounted) setState(() => _loadingGps = false);
    }
  }

  Future<void> _fetchNearby() async {
    setState(() {
      _loadingList = true;
      _error = null;
    });
    try {
      final list = await MachineryService.getNearby(
        lat: _farmerOrigin?.latitude,
        lng: _farmerOrigin?.longitude,
        maxKm: _farmerOrigin != null ? _selectedMaxKm : null,
      );
      if (!mounted) return;
      setState(() {
        _items = list;
        _loadingList = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loadingList = false;
      });
    }
  }

  void _showMachineSheet(MachineryModel m) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: _nbPaleGreen,
                  child: Icon(m.icon, color: _nbGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: _nbForest,
                        ),
                      ),
                      Text(
                        '${m.category} • ${m.location}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '₹${m.pricePerDay.toStringAsFixed(0)}/day',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _nbGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (m.ownerName.isNotEmpty) Text('Owner: ${m.ownerName}'),
            Text(
              m.distanceKm != null
                  ? 'Straight-line distance (Haversine): ${m.distanceKm!.toStringAsFixed(2)} km'
                  : 'Distance: Location unavailable',
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: _nbForest),
                onPressed: () {
                  Navigator.pop(ctx);
                  widget.onSelectMachine(m);
                },
                icon: const Icon(Icons.calendar_month, size: 18),
                label: const Text('Book Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final markers = <FarmMapMarker>[
      if (_farmerOrigin != null)
        FarmMapMarker(
          id: 'farmer_origin',
          point: _farmerOrigin!,
          label: 'Your Location',
          subtitle:
              '${_farmerOrigin!.latitude.toStringAsFixed(5)}, ${_farmerOrigin!.longitude.toStringAsFixed(5)}',
          type: FarmMarkerType.farmer,
        ),
      ..._items.where((m) => m.hasValidCoordinates).map(
            (m) => FarmMapMarker(
              id: m.id,
              point: LatLng(m.latitude!, m.longitude!),
              label: m.name,
              subtitle: m.distanceKm != null
                  ? '${m.distanceKm!.toStringAsFixed(2)} km (straight-line)'
                  : m.location,
              type: FarmMarkerType.availableMachinery,
              onTap: () => _showMachineSheet(m),
            ),
          ),
    ];

    return RefreshIndicator(
      onRefresh: _fetchNearby,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_nbForest, _nbGreen]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.near_me_rounded, color: _nbGold, size: 28),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Nearby Machinery Finder',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _farmerOrigin != null
                      ? 'Origin: ${_farmerOrigin!.latitude.toStringAsFixed(4)}, ${_farmerOrigin!.longitude.toStringAsFixed(4)} • Sorted nearest first (Haversine straight-line km)'
                      : 'Acquire your GPS location to calculate Haversine straight-line distances to listed machinery.',
                  style: const TextStyle(color: Color(0xFFD9E9DC), fontSize: 12),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _nbGold,
                        foregroundColor: _nbForest,
                      ),
                      onPressed: _loadingGps ? null : _acquireGps,
                      icon: _loadingGps
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _nbForest,
                              ),
                            )
                          : const Icon(Icons.my_location, size: 18),
                      label: Text(
                        _farmerOrigin == null
                            ? 'Use My Location'
                            : 'Refresh My GPS',
                      ),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      onPressed: () => setState(() => _showMap = !_showMap),
                      icon: Icon(_showMap ? Icons.list : Icons.map_outlined, size: 18),
                      label: Text(_showMap ? 'List Only' : 'Show Map'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _radiusOptions.map((opt) {
              final selected = _selectedMaxKm == opt.maxKm;
              return ChoiceChip(
                label: Text(opt.label),
                selected: selected,
                selectedColor: const Color(0xFFDCE9D9),
                onSelected: (_) {
                  setState(() => _selectedMaxKm = opt.maxKm);
                  _fetchNearby();
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 6),
          const Text(
            'Note: Filter distances use straight-line Haversine calculation, not actual driving road distance. Listings without GPS coordinates appear as "Location unavailable" and are excluded from radius filters.',
            style: TextStyle(fontSize: 11, color: Colors.black54),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Card(
              color: const Color(0xFFFCE8E6),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_error!, style: TextStyle(color: Colors.red.shade800)),
              ),
            ),
          ],
          if (_showMap) ...[
            const SizedBox(height: 14),
            FarmMapWidget(
              markers: markers,
              selectedPoint: _focusPoint,
              height: 260,
              emptyTitle: 'No mapped coordinates yet',
              emptySubtitle:
                  'Tap "Use My Location" or ask owners to save machinery GPS coordinates.',
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Available Listings (${_items.length})',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: _nbForest,
            ),
          ),
          const SizedBox(height: 8),
          if (_loadingList)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_items.isEmpty)
            const Card(
              color: Colors.white,
              elevation: 0,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No available machinery matches this distance filter.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            )
          else
            ..._items.map(_buildCard),
        ],
      ),
    );
  }

  Widget _buildCard(MachineryModel m) => Card(
        color: Colors.white,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE6EBDD)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: _nbPaleGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(m.icon, color: _nbGreen, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: _nbForest,
                          ),
                        ),
                        Text(
                          '${m.category} • ${m.location}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                        if (m.ownerName.isNotEmpty)
                          Text(
                            'Owner: ${m.ownerName}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${m.pricePerDay.toStringAsFixed(0)}/day',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _nbGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Chip(
                        visualDensity: VisualDensity.compact,
                        backgroundColor: m.hasValidCoordinates
                            ? _nbPaleGreen
                            : Colors.grey.shade200,
                        label: Text(
                          m.distanceKm != null
                              ? '${m.distanceKm!.toStringAsFixed(1)} km'
                              : (m.hasValidCoordinates
                                  ? 'Mapped'
                                  : 'Location unavailable'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: m.hasValidCoordinates
                                ? _nbForest
                                : Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (m.hasValidCoordinates)
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _showMap = true;
                          _focusPoint = LatLng(m.latitude!, m.longitude!);
                        });
                      },
                      icon: const Icon(Icons.map_outlined, size: 16),
                      label: const Text('View on Map'),
                    ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: _nbForest),
                    onPressed: () => widget.onSelectMachine(m),
                    icon: const Icon(Icons.calendar_month, size: 16),
                    label: const Text('Book Now'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}
