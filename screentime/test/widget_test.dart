import 'package:flutter_test/flutter_test.dart';
import 'package:screentime/main.dart';

void main() {
  testWidgets('screen time probe renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ScreenTimeProbeApp());
    expect(find.text('Screen Time Probe'), findsOneWidget);
  });
}
