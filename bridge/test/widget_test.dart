import 'package:bridge/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('bridge probe renders', (WidgetTester tester) async {
    await tester.pumpWidget(const BridgeProbeApp());
    expect(find.text('Native Bridge Probe'), findsOneWidget);
  });
}
