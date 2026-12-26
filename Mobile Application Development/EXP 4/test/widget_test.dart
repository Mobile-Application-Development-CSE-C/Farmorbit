import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:farmorbit/main.dart';
import 'package:farmorbit/models/booking_model.dart';
import 'package:farmorbit/models/machinery_model.dart';
import 'package:farmorbit/models/notification_model.dart';
import 'package:farmorbit/models/user_model.dart';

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
}
