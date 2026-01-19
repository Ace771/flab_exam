import 'package:flutter/material.dart';
import '../controllers/theme_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';

class OnboardingScreen extends StatefulWidget {
  final ThemeController theme;
  const OnboardingScreen({super.key, required this.theme});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final pc = PageController();
  int index = 0;

  void goLogin() => Navigator.pushReplacementNamed(context, '/login');

  @override
  Widget build(BuildContext context) {
    final pages = [
      _OnPage(Icons.dashboard_customize_outlined, "Modern HR Demo", "User ยื่นลา • Admin อนุมัติ/ปฏิเสธ"),
      _OnPage(Icons.swipe_outlined, "Smart List", "ปัดขวาแก้ไข • ปัดซ้ายลบ • ลากจัดลำดับ"),
      _OnPage(Icons.dark_mode_outlined, "Dark Mode", "สลับโหมดมืดได้ทั้งแอป"),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Welcome"),
        actions: [
          IconButton(
            icon: Icon(widget.theme.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: widget.theme.toggle,
          )
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.brandGradient(0.16)),
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: pc,
                onPageChanged: (i) => setState(() => index = i),
                children: pages.map(_pageCard).toList(),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final active = i == index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.all(4),
                  width: active ? 18 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: active ? AppColors.primary : Colors.grey.withOpacity(0.5),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: "Skip",
                      isSecondary: true,
                      icon: Icons.fast_forward_outlined,
                      onPressed: goLogin,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      text: index == 2 ? "Start" : "Next",
                      icon: Icons.arrow_forward_outlined,
                      onPressed: () {
                        if (index == 2) return goLogin();
                        pc.nextPage(duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageCard(_OnPage p) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: AppCard(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppColors.brandGradient(1)),
                child: Icon(p.icon, size: 40, color: Colors.white),
              ),
              const SizedBox(height: 18),
              Text(p.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text(p.desc, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnPage {
  final IconData icon;
  final String title;
  final String desc;
  _OnPage(this.icon, this.title, this.desc);
}
