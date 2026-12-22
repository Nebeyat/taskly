import 'package:flutter_test/flutter_test.dart';
import 'package:taskly/main.dart';

void main() {
  testWidgets('TasklyApp renders SplashScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const TasklyApp());
    expect(find.text('Taskly'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1700));
  });
}