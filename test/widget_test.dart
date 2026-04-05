import 'package:flutter_test/flutter_test.dart';
import 'package:meeting/main.dart';

void main() {
  testWidgets('Lobby loads', (WidgetTester tester) async {
    await tester.pumpWidget(const MeetingApp());
    await tester.pump();
    expect(find.textContaining('Host (agent)'), findsOneWidget);
  });
}
