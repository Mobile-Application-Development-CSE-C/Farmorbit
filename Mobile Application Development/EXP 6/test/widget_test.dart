import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:farmorbit/main.dart';
import 'package:farmorbit/models/booking_model.dart';
import 'package:farmorbit/models/machinery_model.dart';
import 'package:farmorbit/models/notification_model.dart';
import 'package:farmorbit/models/tracking_model.dart';
import 'package:farmorbit/models/user_model.dart';
import 'package:farmorbit/screens/background_processing_panel.dart';
import 'package:farmorbit/screens/gps_location_screen.dart';
import 'package:farmorbit/screens/nearby_machinery_screen.dart';
import 'package:farmorbit/services/background_processor.dart';
import 'package:farmorbit/services/location_service.dart';
import 'package:farmorbit/services/routing_service.dart';
import 'package:latlong2/latlong.dart';

void main() {
  testWidgets('FarmOrbit landing page test', (WidgetTester tester) async {
    await tester.pumpWidget(const FarmOrbitApp());

    expect(find.text('FarmOrbit'), findsOneWidget);
    expect(find.text('SMART AGRICULTURE PLATFORM'), findsOneWidget);
    expect(find.textContaining('Get Started'), findsOneWidget);
    expect(find.text('Why FarmOrbit?'), findsOneWidget);
  });

  testWidgets('Login page role selection and validation test',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: LoginPage(initialRole: 'Owner')),
    );

    expect(find.text('Welcome Back!'), findsOneWidget);
    final btn = find.widgetWithText(FilledButton, 'Login');
    await tester.ensureVisible(btn);
    await tester.tap(btn);
    await tester.pump();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(
      find.text('Password must contain at least 6 characters'),
      findsOneWidget,
    );
  });

  testWidgets('Register page form validation test',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

    final btn = find.widgetWithText(FilledButton, 'Create Account');
    await tester.ensureVisible(btn);
    await tester.tap(btn);
    await tester.pump();
    expect(
      find.text('Enter your full name (at least 2 characters)'),
      findsOneWidget,
    );
    expect(find.text('Enter a valid email'), findsOneWidget);
  });

  test('Model serialization parses populated backend payloads safely', () {
    final user = UserModel.fromJson({
      'id': 'u1',
      'fullName': 'Test Farmer',
      'email': 'farmer@test.local',
      'role': 'farmer',
      'phoneNumber': '9999999999',
      'location': 'Pune',
    });
    expect(user.isFarmer, isTrue);
    expect(user.isOwner, isFalse);

    final machine = MachineryModel.fromJson({
      '_id': 'm1',
      'name': 'John Deere Tractor',
      'category': 'Tractor',
      'description': '50 HP utility tractor',
      'pricePerDay': 1200,
      'location': 'Nashik',
      'availability': true,
      'ownerId': {'_id': 'o1', 'fullName': 'Owner One', 'location': 'Nashik'},
      'maintenanceStatus': 'operational',
    });
    expect(machine.ownerName, 'Owner One');
    expect(machine.pricePerDay, 1200.0);
    expect(machine.toCardMap()['price'], '₹1200 / day');

    final booking = BookingModel.fromJson({
      '_id': 'b1',
      'machineryId': {
        '_id': 'm1',
        'name': 'John Deere Tractor',
        'category': 'Tractor',
        'pricePerDay': 1200,
        'location': 'Nashik',
      },
      'farmerId': {
        '_id': 'u1',
        'fullName': 'Test Farmer',
        'email': 'farmer@test.local',
        'phoneNumber': '9999999999',
      },
      'startDate': '2026-12-25T00:00:00.000Z',
      'endDate': '2026-12-28T00:00:00.000Z',
      'totalCost': 3600,
      'bookingStatus': 'confirmed',
      'operatorRequested': true,
      'transportRequested': false,
    });
    expect(booking.durationDays, 3);
    expect(booking.operatorRequested, isTrue);
    expect(booking.farmerEmail, 'farmer@test.local');

    final notification = NotificationModel.fromJson({
      '_id': 'n1',
      'title': 'Booking Confirmed',
      'message': 'Your tractor booking is confirmed.',
      'type': 'booking_confirmed',
      'relatedBookingId': 'b1',
      'relatedMachineryId': 'm1',
      'isRead': false,
      'createdAt': DateTime.now().toIso8601String(),
    });
    expect(notification.isBookingRelated, isTrue);
    expect(notification.isRead, isFalse);
    expect(notification.copyWith(isRead: true).isRead, isTrue);
    expect(notification.formattedTimestamp, 'Just now');
  });

  test('BackgroundProcessor executes real Dart Isolate and aggregates records',
      () async {
    expect(BackgroundProcessor.isTrueIsolateSupported, isTrue);
    final result = await BackgroundProcessor.processFarmData(
      const FarmProcessingInput(
        totalRecords: 10000,
        liveMachinery: [
          FarmMachinerySnapshot(
            category: 'Tractor',
            pricePerDay: 1500,
            availability: true,
          ),
        ],
        liveBookings: [
          FarmBookingSnapshot(
            category: 'Tractor',
            totalCost: 3000,
            status: 'confirmed',
          ),
        ],
      ),
    );

    expect(result.totalRecordsProcessed, 10000);
    expect(result.liveRecordsIncluded, 2);
    expect(result.totalBookingRecords, 10000);
    expect(result.availableMachineryCount + result.unavailableMachineryCount, 10000);
    expect(
      result.confirmedCount +
          result.completedCount +
          result.pendingCount +
          result.rejectedCount +
          result.cancelledCount,
      10000,
    );
    expect(result.totalBookingRevenue, greaterThan(0));
    expect(result.categorySummaries.length, 5);
    expect(result.executionMode, contains('Isolate.run'));
  });

  testWidgets('BackgroundProcessingPanel renders and stays responsive on tap',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BackgroundProcessingPanel(
            liveMachinery: [],
            liveBookings: [],
          ),
        ),
      ),
    );

    expect(find.text('Background Farm Data Processing'), findsOneWidget);
    expect(find.text('IDLE'), findsOneWidget);
    expect(find.text('Start Background Processing'), findsOneWidget);

    await tester.tap(find.text('Tap Test'));
    await tester.pump();
    expect(find.textContaining('Tap count: 1'), findsOneWidget);
  });

  test('GpsReading formats coordinates, URL, and profile location properly', () {
    final reading = GpsReading(
      latitude: 19.9975,
      longitude: 73.7898,
      accuracyMeters: 12.5,
      altitudeMeters: 560.2,
      speedMps: 1.5,
      timestamp: DateTime(2026, 12, 29, 15, 30, 0),
      sourceLabel: 'Device GPS Hardware (Android / Mobile)',
    );
    expect(reading.coordinatesText, '19.997500, 73.789800');
    expect(
      reading.openStreetMapUrl,
      contains('openstreetmap.org/?mlat=19.997500&mlon=73.789800'),
    );
    expect(reading.profileLocationText, contains('19.9975, 73.7898'));

    final distance = LocationService.distanceKm(19.9975, 73.7898, 19.0760, 72.8777);
    expect(distance, greaterThan(100));
    expect(distance, lessThan(200));
  });

  testWidgets('GpsLocationPanel renders controls and status cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GpsLocationPanel(onLocationSaved: () {}),
        ),
      ),
    );

    expect(find.text('GPS Location Manager'), findsOneWidget);
    expect(find.text('Get Current Location'), findsOneWidget);
    expect(find.text('Start Tracking'), findsOneWidget);
    expect(find.text('FarmOrbit Profile Location'), findsOneWidget);
    expect(find.text('Save Current Coordinates to Profile'), findsOneWidget);
  });

  test('RoutingService Haversine and DeliveryTrackingModel parse cleanly', () {
    final km = RoutingService.haversineKm(
      const LatLng(19.9975, 73.7898),
      const LatLng(19.0760, 72.8777),
    );
    expect(km, greaterThan(130));
    expect(km, lessThan(150));

    final tracking = DeliveryTrackingModel.fromJson({
      'id': 't1',
      'bookingId': 'b1',
      'machineryName': 'John Deere Tractor',
      'machineryLocation': 'Nashik',
      'farmerName': 'Test Farmer',
      'bookingStatus': 'confirmed',
      'deliveryStatus': 'on_the_way',
      'allowedNextStatuses': ['approaching_destination', 'arrived_at_farm'],
      'sharingActive': true,
      'isStale': false,
      'currentLatitude': 19.99,
      'currentLongitude': 73.78,
      'destinationLatitude': 20.00,
      'destinationLongitude': 73.79,
      'straightLineRemainingKm': 1.52,
      'statusHistory': [
        {
          'status': 'booking_confirmed',
          'updatedAt': '2026-12-29T10:00:00.000Z',
          'note': 'Confirmed',
        },
        {
          'status': 'on_the_way',
          'updatedAt': '2026-12-29T11:00:00.000Z',
          'note': 'En route',
        },
      ],
    });
    expect(tracking.hasCurrent, isTrue);
    expect(tracking.hasDestination, isTrue);
    expect(tracking.statusMeta.label, 'On the Way');
    expect(DeliveryStatusMeta.steps.length, 7);
    expect(DeliveryStatusMeta.indexForKey(tracking.deliveryStatus), 3);

    const routeErr = RouteResult(errorMessage: 'Offline');
    expect(routeErr.isSuccess, isFalse);
    expect(routeErr.formattedDuration, 'Unavailable');
  });

  testWidgets('NearbyMachineryPanel renders distance filters and controls',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NearbyMachineryPanel(onSelectMachine: (_) async {}),
        ),
      ),
    );

    expect(find.text('Nearby Machinery Finder'), findsOneWidget);
    expect(find.text('Within 5 km'), findsOneWidget);
    expect(find.text('Within 10 km'), findsOneWidget);
    expect(find.text('Within 25 km'), findsOneWidget);
    expect(find.text('Within 50 km'), findsOneWidget);
    expect(find.text('All Available'), findsOneWidget);
  });
}
