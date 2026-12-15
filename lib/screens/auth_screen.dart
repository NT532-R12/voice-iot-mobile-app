import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/app_state.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  final confirm = TextEditingController();
  final backend = TextEditingController();
  bool initialized = false;
  bool signup = false, busy = false, showPassword = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) {
      backend.text = context.read<AppState>().backendUrl;
      initialized = true;
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    confirm.dispose();
    backend.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      final state = context.read<AppState>();
      await state.saveSettings(backend.text, state.deviceId, state.geminiApiKey);
      await state.signIn(email.text, password.text, username: signup ? name.text : null);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppPalette.surfaceDark : AppPalette.surfaceLight;
    final border = isDark ? AppPalette.borderDark : AppPalette.borderLight;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(22, MediaQuery.of(context).padding.top + 18, 22, 42),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1D4ED8), AppPalette.primaryDeep, Color(0xFF0F172A)],
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withOpacity(0.24)),
                            ),
                            child: const Icon(Icons.graphic_eq_rounded, color: Colors.white),
                          ),
                          const SizedBox(width: 10),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Voice IoT Portal', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                              Text('NT532 · Edge AI & k0s', style: TextStyle(color: Color(0xFFBFDBFE), fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.white.withOpacity(0.14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        onPressed: () => state.setLanguage(!state.vi),
                        icon: const Icon(Icons.language, size: 18),
                        label: Text(state.vi ? 'VI' : 'EN'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text('VI · EN · JA MULTILINGUAL VOICE', style: TextStyle(color: Color(0xFFE0F2FE), fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    signup ? s.createAccount : s.welcomeTitle,
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.t('Quản trị tài khoản qua Server · Firebase chỉ lưu âm thanh', 'Server-managed user auth · Firebase audio storage'),
                    style: const TextStyle(color: Color(0xFFDBEAFE), fontSize: 12),
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -22),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: border),
                      boxShadow: [
                        BoxShadow(color: AppPalette.primaryDeep.withOpacity(isDark ? 0.35 : 0.08), blurRadius: 24, offset: const Offset(0, 10)),
                      ],
                    ),
                    child: Form(
                      key: form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(signup ? s.signUp : s.login, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: backend,
                            keyboardType: TextInputType.url,
                            decoration: InputDecoration(
                              labelText: s.backendUrl,
                              helperText: s.backendUrlHelper,
                              prefixIcon: const Icon(Icons.dns_outlined),
                            ),
                            validator: (v) => v == null || v.trim().isEmpty ? s.t('Nhập địa chỉ backend', 'Enter backend URL') : null,
                          ),
                          if (signup) ...[
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: name,
                              decoration: InputDecoration(labelText: s.username, prefixIcon: const Icon(Icons.person_outline)),
                              validator: (v) => v == null || v.trim().isEmpty ? s.enterUsername : null,
                            ),
                          ],
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: email,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(labelText: s.email, prefixIcon: const Icon(Icons.email_outlined)),
                            validator: (v) => v == null || !v.contains('@') ? s.enterEmail : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: password,
                            obscureText: !showPassword,
                            decoration: InputDecoration(
                              labelText: s.password,
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(showPassword ? Icons.visibility_off : Icons.visibility),
                                onPressed: () => setState(() => showPassword = !showPassword),
                              ),
                            ),
                            validator: (v) => v == null || v.length < 8 ? s.passwordTooShort : null,
                          ),
                          if (signup) ...[
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: confirm,
                              obscureText: !showPassword,
                              decoration: InputDecoration(labelText: s.confirmPassword, prefixIcon: const Icon(Icons.lock_reset)),
                              validator: (v) => v != password.text ? s.passwordMismatch : null,
                            ),
                          ],
                          const SizedBox(height: 18),
                          FilledButton(
                            onPressed: !busy ? submit : null,
                            child: Text(busy ? s.pleaseWait : signup ? s.signUp : s.login),
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: !busy ? () => setState(() => signup = !signup) : null,
                            child: Text(signup ? s.haveAccount : s.noAccount),
                          ),
                          const Divider(height: 20),
                          OutlinedButton.icon(
                            onPressed: busy
                                ? null
                                : () async {
                                    try {
                                      await state.saveSettings(backend.text, state.deviceId, state.geminiApiKey);
                                      await state.setLocal(true);
                                    } catch (e) {
                                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                                    }
                                  },
                            icon: const Icon(Icons.developer_board_outlined, size: 18),
                            label: Text(s.continueLocal),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
