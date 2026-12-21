
import 'package:flutter_test/flutter_test.dart';
import 'package:farmorbit/main.dart';

void main() {
  testWidgets('FarmOrbit landing page test',
      (WidgetTester tester) async {

    await tester.pumpWidget(const FarmOrbitApp());

    expect(find.text('FarmOrbit'), findsOneWidget);

    expect(
      find.textContaining('Get Started'),
      findsOneWidget,
    );
  });
}
