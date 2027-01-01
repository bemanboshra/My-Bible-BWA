import 'package:flutter_test/flutter_test.dart';
import 'package:bible_tracker/app/bible_tracker_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Bible Tracker app mounts cleanly', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const BibleTrackerApp());
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.byType(BibleTrackerApp), findsOneWidget);
  });
}