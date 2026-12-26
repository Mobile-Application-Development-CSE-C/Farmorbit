import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:exp2_layouts_events/main.dart';

void main() {
  testWidgets('EXP 2 verifies all required layout managers and drawer items',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FarmOrbitLayoutsApp());

    expect(find.text('Farmer • Overview'), findsOneWidget);
    expect(find.text('Hello, Farmer! 🌱'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Find Machinery'), findsOneWidget);
    expect(find.text('Smart Match'), findsOneWidget);
    expect(find.text('My Bookings'), findsOneWidget);
    expect(find.text('Group Rental'), findsOneWidget);
    expect(find.text('Popular Machinery'), findsOneWidget);

    // Trigger View button so Positioned badge renders inside Stack
    await tester.tap(find.text('View').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK')); // TextButton onPressed
    await tester.pumpAndSettle();

    // All 11 required layout managers
    expect(find.byType(Container), findsWidgets);
    expect(find.byType(Row), findsWidgets);
    expect(find.byType(Column), findsWidgets);
    expect(find.byType(Stack), findsWidgets);
    expect(find.byType(Positioned), findsWidgets);
    expect(find.byType(Expanded), findsWidgets);
    expect(find.byType(Flexible), findsWidgets);
    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(Padding), findsWidgets);
    expect(find.byType(Card), findsWidgets);
    expect(find.byType(ListView), findsWidgets);

    // Open navigation drawer and verify all 10 items
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text('Farmer Account'), findsOneWidget);
    expect(find.text('Welcome to FarmOrbit'), findsOneWidget);
    expect(find.text('Smart Recommendation'), findsOneWidget);
    expect(find.text('Find Operators'), findsOneWidget);
    expect(find.text('Transport Coordination'), findsOneWidget);
    expect(find.text('Cost Estimator'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
  });

  testWidgets('EXP 2 verifies InkWell, GestureDetector, TextField, and ElevatedButton events',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FarmOrbitLayoutsApp());

    // GestureDetector onTap on machinery icon inside Card
    await tester.tap(
      find.descendant(
        of: find.byType(Card).first,
        matching: find.byType(GestureDetector),
      ).first,
    );
    await tester.pump();
    expect(find.textContaining('selected.'), findsOneWidget);

    // InkWell onTap on Quick Action tile
    await tester.tap(find.text('Find Machinery'));
    await tester.pumpAndSettle();
    expect(find.text('Farmer • Find Machinery'), findsOneWidget);

    // TextField onChanged filtering + ChoiceChip selection
    await tester.enterText(find.byType(TextField), 'Rotavator');
    await tester.pump();
    expect(find.text('Rotavator'), findsWidgets);
    expect(find.text('Tractor'), findsOneWidget); // Category chip only

    // IconButton onPressed for Notifications bell
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Farmer • Notifications'), findsOneWidget);

    // Drawer navigation to Cost Estimator and ElevatedButton onPressed
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cost Estimator'));
    await tester.pumpAndSettle();
    expect(find.text('Farmer • Cost Estimator'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Calculate Total'));
    await tester.pumpAndSettle();
    expect(find.textContaining('₹1600.00'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  });
}
