import 'package:flutter/material.dart';
import '../controllers/theme_controller.dart';
import '../controllers/session_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';

class LoginScreen extends StatefulWidget {
  final ThemeController theme;
  final SessionController session;
  const LoginScreen({super.key, required this.theme, required this.session});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController(text: "user@hr.com");
  final passCtrl = TextEditingController(text: "123456");
  bool showPass = false;

  void submit() {
    if (!formKey.currentState!.validate()) return;
    final ok = widget.session.login(emailCtrl.text, passCtrl.text);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Login ไม่สำเร็จ")));
      return;
    }
    Navigator.pushReplacementNamed(context, '/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
        actions: [
          IconButton(
            icon: Icon(widget.theme.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: widget.theme.toggle,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.brandGradient(0.14)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: AppCard(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(22),
              child: Form(
                key: formKey,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Sign in (Demo)", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "User: user@hr.com / 123456\nAdmin: admin@hr.com / 123456",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(labelText: "Email", prefixIcon: Icon(Icons.mail_outline)),
                    validator: (v) {
                      final s = (v ?? "").trim();
                      if (s.isEmpty) return "กรุณากรอก Email";
                      if (!s.contains("@")) return "รูปแบบ Email ไม่ถูกต้อง";
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: passCtrl,
                    obscureText: !showPass,
                    decoration: InputDecoration(
                      labelText: "Password",
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(showPass ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => showPass = !showPass),
                      ),
                    ),
                    validator: (v) {
                      final s = (v ?? "");
                      if (s.isEmpty) return "กรุณากรอก Password";
                      if (s.length < 6) return "Password ต้องอย่างน้อย 6 ตัว";
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(width: double.infinity, child: AppButton(text: "Login", icon: Icons.arrow_forward_outlined, onPressed: submit)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
