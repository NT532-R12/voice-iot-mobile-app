import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:voice_iot_mobile_app/providers/app_state.dart';
import 'package:voice_iot_mobile_app/screens/auth_screen.dart';

class FakeAppState extends AppState {
  String? submittedEmail, submittedPassword, submittedUsername, savedUrl;
  @override
  Future<void> saveSettings(String url, String id, String key) async { savedUrl = url; }
  @override
  Future<void> signIn(String email, String password, {String? username}) async {
    submittedEmail = email;
    submittedPassword = password;
    submittedUsername = username;
  }
}

void main() {
  testWidgets('registers through backend with configured URL', (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = FakeAppState();
    await tester.pumpWidget(ChangeNotifierProvider<AppState>.value(value: state, child: const MaterialApp(home: AuthScreen())));
    await tester.tap(find.text('Chưa có tài khoản? Đăng ký'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'http://localhost:8000');
    await tester.enterText(find.byType(TextFormField).at(1), 'Demo');
    await tester.enterText(find.byType(TextFormField).at(2), 'demo@example.com');
    await tester.enterText(find.byType(TextFormField).at(3), 'password123');
    await tester.enterText(find.byType(TextFormField).at(4), 'password123');
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng ký'));
    await tester.pumpAndSettle();
    expect(state.savedUrl, 'http://localhost:8000');
    expect(state.submittedEmail, 'demo@example.com');
    expect(state.submittedUsername, 'Demo');
    expect(state.submittedPassword, 'password123');
  });
}
