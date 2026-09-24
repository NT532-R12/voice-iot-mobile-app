import 'package:flutter_test/flutter_test.dart';
import 'package:voice_iot_mobile_app/main.dart';

void main() {
  testWidgets('renders the Smart Room dashboard', (tester) async {
    await tester.pumpWidget(const VoiceIotApp());
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('SMART ROOM'), findsOneWidget);
    expect(find.text('RASPBERRY PI'), findsOneWidget);
    expect(find.text('Temperature'), findsOneWidget);
  });
}
