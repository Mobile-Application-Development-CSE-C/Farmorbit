import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import 'farm_map_widget.dart';

const Color _forest = Color(0xFF183D2A);
const Color _green = Color(0xFF245C3A);
const Color _paleGreen = Color(0xFFEAF1E7);
const Color _gold = Color(0xFFE6A83B);

class GpsLocationPanel extends StatefulWidget {
  const GpsLocationPanel({
    super.key,
    required this.onLocationSaved,
  });

  final VoidCallback onLocationSaved;

  @override
  State<GpsLocationPanel> createState() => _GpsLocationPanelState();
}

class _GpsLocationPanelState extends State<GpsLocationPanel> {
  FarmLocationPermission _permission = FarmLocationPermission.denied;
  GpsReading? _current;
  LatLng? _manualPin;
  final List<GpsReading> _history = [];
  StreamSubscription<GpsReading>? _subscription;

  final _manualLatCtrl = TextEditingController();
  final _manualLngCtrl = TextEditingController();

  bool _loading = false;
  bool _tracking = false;
  bool _savingProfile = false;
  bool _savingCoords = false;
  bool _sharingActive = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final saved = AuthService.currentUser?.locationCoords;
    if (saved != null && saved.isValid) {
      _manualPin = LatLng(saved.latitude!, saved.longitude!);
      _manualLatCtrl.text = saved.latitude!.toStringAsFixed(6);
      _manualLngCtrl.text = saved.longitude!.toStringAsFixed(6);
      _sharingActive = saved.sharingActive;
    }
    _checkPermission();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _manualLatCtrl.dispose();
    _manualLngCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkPermission() async {
    try {
      final status = await LocationService.checkStatus();
      if (mounted) setState(() => _permission = status);
    } catch (_) {
      // Keep default state when platform plugin is unavailable (e.g., widget tests).
    }
  }

  void _snack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : _forest,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _recordReading(GpsReading reading) {
    setState(() {
      _current = reading;
      _permission = FarmLocationPermission.granted;
      _error = null;
      _history.insert(0, reading);
      if (_history.length > 10) {
        _history.removeLast();
      }
    });
  }

  Future<void> _getCurrentLocation() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final reading = await LocationService.getCurrentLocation();
      if (!mounted) return;
      _recordReading(reading);
      _manualLatCtrl.text = reading.latitude.toStringAsFixed(6);
      _manualLngCtrl.text = reading.longitude.toStringAsFixed(6);
      _snack('Location updated (${reading.coordinatesText}).');
    } on LocationFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _error = failure.message;
        if (failure.permissionState != null) {
          _permission = failure.permissionState!;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Failed to retrieve location: $error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleTracking() async {
    if (_tracking) {
      await _stopTracking();
      return;
    }

    setState(() => _error = null);
    try {
      final stream = await LocationService.getLocationStream();
      if (!mounted) return;
      _subscription?.cancel();
      _subscription = stream.listen(
        (reading) {
          if (!mounted) return;
          _recordReading(reading);
        },
        onError: (Object err) {
          if (!mounted) return;
          setState(() {
            _error = 'Live tracking error: $err';
            _tracking = false;
          });
        },
      );
      setState(() {
        _tracking = true;
        _permission = FarmLocationPermission.granted;
      });
      _snack('Live location tracking started.');
    } on LocationFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _error = failure.message;
        _tracking = false;
        if (failure.permissionState != null) {
          _permission = failure.permissionState!;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not start location tracking: $error';
        _tracking = false;
      });
    }
  }

  Future<void> _stopTracking() async {
    await _subscription?.cancel();
    _subscription = null;
    if (!mounted) return;
    setState(() => _tracking = false);
    _snack('Live location tracking stopped.');
  }

  Future<void> _copyText(String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    _snack('$label copied to clipboard.');
  }

  Future<void> _saveToProfile() async {
    final reading = _current;
    final user = AuthService.currentUser;
    if (reading == null || user == null) return;
    setState(() => _savingProfile = true);
    try {
      await AuthService.updateProfile(
        fullName: user.fullName,
        phoneNumber: user.phoneNumber,
        location: reading.profileLocationText,
      );
      await LocationService.saveUserLocation(
        latitude: reading.latitude,
        longitude: reading.longitude,
        accuracy: reading.accuracyMeters,
      );
      if (!mounted) return;
      setState(() => _manualPin = LatLng(reading.latitude, reading.longitude));
      widget.onLocationSaved();
      _snack('Saved coordinates to your FarmOrbit profile in MongoDB.');
    } on ApiException catch (error) {
      _snack(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _saveManualOrPinnedCoords() async {
    final lat = double.tryParse(_manualLatCtrl.text.trim());
    final lng = double.tryParse(_manualLngCtrl.text.trim());
    if (lat == null || lng == null || lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      _snack(
        'Enter valid latitude (-90 to 90) and longitude (-180 to 180).',
        isError: true,
      );
      return;
    }
    setState(() => _savingCoords = true);
    try {
      await LocationService.saveUserLocation(
        latitude: lat,
        longitude: lng,
      );
      if (!mounted) return;
      setState(() => _manualPin = LatLng(lat, lng));
      widget.onLocationSaved();
      final isOwner = AuthService.currentUser?.isOwner == true;
      _snack(
        isOwner
            ? 'Operating location saved to MongoDB.'
            : 'Delivery destination saved to MongoDB.',
      );
    } on ApiException catch (error) {
      _snack(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _savingCoords = false);
    }
  }

  Future<void> _toggleOwnerSharing(bool enabled) async {
    final activeLat = _current?.latitude ?? _manualPin?.latitude;
    final activeLng = _current?.longitude ?? _manualPin?.longitude;
    if (enabled && (activeLat == null || activeLng == null)) {
      _snack(
        'Fetch your current location or save coordinates before enabling sharing.',
        isError: true,
      );
      return;
    }
    try {
      await LocationService.saveUserLocation(
        latitude: activeLat,
        longitude: activeLng,
        accuracy: _current?.accuracyMeters,
        sharingActive: enabled,
      );
      if (!mounted) return;
      setState(() => _sharingActive = enabled);
      widget.onLocationSaved();
      _snack(
        enabled
            ? 'Owner location sharing is now active.'
            : 'Owner location sharing stopped.',
      );
    } on ApiException catch (error) {
      _snack(error.message, isError: true);
    }
  }

  String get _permissionLabel {
    switch (_permission) {
      case FarmLocationPermission.granted:
        return 'GRANTED';
      case FarmLocationPermission.denied:
        return 'NOT GRANTED';
      case FarmLocationPermission.deniedForever:
        return 'DENIED FOREVER';
      case FarmLocationPermission.serviceDisabled:
        return 'SERVICE OFF';
    }
  }

  Color get _permissionColor {
    switch (_permission) {
      case FarmLocationPermission.granted:
        return _green;
      case FarmLocationPermission.denied:
        return Colors.orange.shade800;
      case FarmLocationPermission.deniedForever:
      case FarmLocationPermission.serviceDisabled:
        return Colors.red.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOwner = AuthService.currentUser?.isOwner == true;
    final roleLabel = isOwner ? 'Machinery Owner' : 'Farmer';
    final savedLocation = AuthService.currentUser?.location ?? '';
    final savedCoords = AuthService.currentUser?.locationCoords;

    final mapMarkers = <FarmMapMarker>[];
    if (_current != null) {
      mapMarkers.add(
        FarmMapMarker(
          id: 'current_gps',
          point: LatLng(_current!.latitude, _current!.longitude),
          label: isOwner ? 'Current Owner Location' : 'Current Farmer Location',
          subtitle: _current!.coordinatesText,
          type: isOwner ? FarmMarkerType.owner : FarmMarkerType.farmer,
        ),
      );
    }
    if (_manualPin != null) {
      mapMarkers.add(
        FarmMapMarker(
          id: 'saved_pin',
          point: _manualPin!,
          label: isOwner ? 'Saved Operating Location' : 'Saved Delivery Destination',
          subtitle:
              '${_manualPin!.latitude.toStringAsFixed(5)}, ${_manualPin!.longitude.toStringAsFixed(5)}',
          type: isOwner ? FarmMarkerType.owner : FarmMarkerType.destination,
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // Header card matching FarmOrbit style
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_forest, _green]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.location_on_rounded, color: _gold, size: 32),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'GPS Location Manager',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Capture and track your $roleLabel location for farm identification, nearby discovery, and delivery tracking.',
                style: const TextStyle(color: Color(0xFFD9E9DC), height: 1.4),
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
                      kIsWeb ? Icons.language : Icons.gps_fixed,
                      color: _gold,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        LocationService.platformSourceLabel,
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

        // Permission & Controls Card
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
                    const Expanded(
                      child: Text(
                        'Location Controls',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: _forest,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Chip(
                      backgroundColor: _paleGreen,
                      label: Text(
                        _permissionLabel,
                        style: TextStyle(
                          color: _permissionColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _tracking ? _green : Colors.grey.shade400,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _tracking
                            ? 'Live tracking active (distance filter: 5m)'
                            : 'Live tracking stopped',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: _forest),
                    onPressed: _loading ? null : _getCurrentLocation,
                    icon: _loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.my_location_rounded),
                    label: Text(
                      _loading ? 'Fetching Location...' : 'Get Current Location',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor:
                              _tracking ? Colors.red.shade700 : _green,
                          side: BorderSide(
                            color: _tracking ? Colors.red.shade400 : _green,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: _toggleTracking,
                        icon: Icon(
                          _tracking
                              ? Icons.stop_circle_outlined
                              : Icons.play_circle_outline,
                        ),
                        label: Text(
                          _tracking ? 'Stop Tracking' : 'Start Tracking',
                        ),
                      ),
                    ),
                    if (!kIsWeb &&
                        (_permission == FarmLocationPermission.deniedForever ||
                            _permission ==
                                FarmLocationPermission.serviceDisabled)) ...[
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () {
                          if (_permission ==
                              FarmLocationPermission.serviceDisabled) {
                            LocationService.openLocationSettings();
                          } else {
                            LocationService.openAppSettings();
                          }
                        },
                        icon: const Icon(Icons.settings_outlined, size: 18),
                        label: const Text('Settings'),
                      ),
                    ],
                  ],
                ),
                if (isOwner) ...[
                  const Divider(height: 22),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: _green,
                    title: const Text(
                      'Share Operating Location',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: _forest,
                      ),
                    ),
                    subtitle: Text(
                      _sharingActive
                          ? 'Active — saved coordinates shared for deliveries'
                          : 'Inactive — location sharing is paused',
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: _sharingActive,
                    onChanged: _toggleOwnerSharing,
                  ),
                ],
                if (kIsWeb) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Note: On Chrome (localhost/HTTPS), coordinates come from the browser Geolocation API (Wi-Fi/IP/OS location), not dedicated GPS hardware.',
                    style: TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                ],
              ],
            ),
          ),
        ),

        if (_error != null) ...[
          const SizedBox(height: 12),
          Card(
            color: const Color(0xFFFCE8E6),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: TextStyle(color: Colors.red.shade800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: _getCurrentLocation,
                    icon: const Icon(Icons.refresh, size: 17),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ],

        if (_current != null) ...[
          const SizedBox(height: 16),
          _buildReadingCard(_current!),
        ],

        // Real Interactive OpenStreetMap Card
        const SizedBox(height: 14),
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
                Text(
                  isOwner
                      ? 'Interactive Map • Operating Location'
                      : 'Interactive Map • Delivery Destination',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: _forest,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isOwner
                      ? 'Tap anywhere on the map or enter coordinates to set your operating base.'
                      : 'Tap anywhere on the map or enter coordinates to select your farm delivery destination.',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 12),
                FarmMapWidget(
                  markers: mapMarkers,
                  selectedPoint: _manualPin ??
                      (_current != null
                          ? LatLng(_current!.latitude, _current!.longitude)
                          : null),
                  height: 250,
                  onTapCoordinate: (latLng) {
                    setState(() {
                      _manualPin = latLng;
                      _manualLatCtrl.text = latLng.latitude.toStringAsFixed(6);
                      _manualLngCtrl.text = latLng.longitude.toStringAsFixed(6);
                    });
                  },
                ),
                if (_current != null) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () =>
                            _copyText(_current!.coordinatesText, 'Coordinates'),
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: const Text('Copy Coordinates'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _copyText(
                          _current!.openStreetMapUrl,
                          'OpenStreetMap link',
                        ),
                        icon: const Icon(Icons.map_outlined, size: 16),
                        label: const Text('Copy OSM Link'),
                      ),
                    ],
                  ),
                ],
                const Divider(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _manualLatCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Latitude',
                          hintText: '-90 to 90',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _manualLngCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Longitude',
                          hintText: '-180 to 180',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: _green),
                    onPressed: _savingCoords ? null : _saveManualOrPinnedCoords,
                    icon: _savingCoords
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.pin_drop_rounded, size: 18),
                    label: Text(
                      isOwner
                          ? 'Save Operating Location'
                          : 'Save Delivery Destination',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // FarmOrbit Profile Integration Card
        const SizedBox(height: 14),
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
                const Text(
                  'FarmOrbit Profile Location',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: _forest,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  savedLocation.isEmpty
                      ? 'Saved profile text: Not set yet'
                      : 'Saved profile text: $savedLocation',
                  style: const TextStyle(color: Colors.black87, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  savedCoords != null && savedCoords.isValid
                      ? 'Saved coordinates: ${savedCoords.coordinatesText}'
                      : 'Saved coordinates: Not set yet',
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: (_current == null || _savingProfile)
                        ? null
                        : _saveToProfile,
                    icon: _savingProfile
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined, size: 18),
                    label: const Text('Save Current Coordinates to Profile'),
                  ),
                ),
              ],
            ),
          ),
        ),

        if (_history.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Session Location History (${_history.length})',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: _forest,
            ),
          ),
          const SizedBox(height: 8),
          ..._history.map(
            (r) => Card(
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
                  child: Icon(Icons.pin_drop_outlined, color: _green, size: 20),
                ),
                title: Text(
                  r.coordinatesText,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                subtitle: Text(
                  '${r.formattedTimestamp}${r.accuracyMeters != null ? ' • ±${r.accuracyMeters!.toStringAsFixed(1)} m' : ''}',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: IconButton(
                  tooltip: 'Copy coordinates',
                  onPressed: () => _copyText(r.coordinatesText, 'Coordinates'),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildReadingCard(GpsReading r) => Card(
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
                    'Current Location Details',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _forest,
                    ),
                  ),
                  if (r.isMocked)
                    const Chip(
                      backgroundColor: Color(0xFFFFF3E0),
                      label: Text(
                        'MOCKED',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const Divider(height: 18),
              _detailRow('Latitude', '${r.latitude.toStringAsFixed(6)}°'),
              _detailRow('Longitude', '${r.longitude.toStringAsFixed(6)}°'),
              _detailRow(
                'Accuracy',
                r.accuracyMeters != null
                    ? '±${r.accuracyMeters!.toStringAsFixed(1)} meters'
                    : 'Not reported',
              ),
              _detailRow(
                'Altitude',
                r.altitudeMeters != null
                    ? '${r.altitudeMeters!.toStringAsFixed(1)} meters'
                    : 'Not available',
              ),
              _detailRow(
                'Speed',
                r.speedMps != null
                    ? '${r.speedMps!.toStringAsFixed(2)} m/s (${(r.speedMps! * 3.6).toStringAsFixed(1)} km/h)'
                    : 'Not available',
              ),
              _detailRow('Last Updated', r.formattedTimestamp),
              _detailRow('Source', kIsWeb ? 'Browser Geolocation' : 'Device GPS'),
            ],
          ),
        ),
      );

  Widget _detailRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _forest,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );
}
