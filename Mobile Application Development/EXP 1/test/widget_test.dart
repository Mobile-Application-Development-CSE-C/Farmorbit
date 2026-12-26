import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:exp1_login_landing/main.dart';

void main() {
  testWidgets('FarmOrbit landing page displays original branding and navigates to Login',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FarmOrbitApp());

    expect(find.text('FarmOrbit'), findsOneWidget);
    expect(find.text('SMART AGRICULTURE PLATFORM'), findsOneWidget);
    expect(find.textContaining('Get Started'), findsOneWidget);
    expect(find.text('Why FarmOrbit?'), findsOneWidget);

    await tester.tap(find.textContaining('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Farmer'), findsOneWidget);
    expect(find.text('Owner'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
  });

  testWidgets('Login page validates empty fields, toggles password, and logs in',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(
      find.text('Password must contain at least 6 characters'),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.visibility_off));
    await tester.pump();
    expect(find.byIcon(Icons.visibility), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'farmer@test.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'farm1234');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Login Successful!'), findsOneWidget);
  });
}
