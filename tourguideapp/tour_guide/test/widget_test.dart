import 'package:flutter_test/flutter_test.dart';
import 'package:tour_guide/app.dart';

void main() {
  testWidgets('Splash opens, then the login screen appears', (tester) async {
    await tester.pumpWidget(TourGuideApp());
    expect(find.text('Tour Guide'), findsOneWidget);

    // Splash stays for 2 seconds, then moves to the login screen.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });
}
