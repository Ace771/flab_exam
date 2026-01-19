import 'package:flutter/material.dart';
import '../controllers/theme_controller.dart';
import '../controllers/session_controller.dart';
import '../data/leave_store.dart';
import '../models/leave_model.dart'; // ⭐ สำคัญ ต้องมี
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';
import '../widgets/app_button.dart';


class DashboardScreen extends StatelessWidget {
  final ThemeController theme;
  final SessionController session;
  final LeaveStore store;

  const DashboardScreen({super.key, required this.theme, required this.session, required this.store});

  @override
  Widget build(BuildContext context) {
    final pending = store.countStatus(LeaveStatus.pending);
    final approved = store.countStatus(LeaveStatus.approved);
    final rejected = store.countStatus(LeaveStatus.rejected);

    return Scaffold(
      appBar: AppBar(
        title: const Text("HR Dashboard"),
        actions: [
          IconButton(
            icon: Icon(theme.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: theme.toggle,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _hero(context),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _stat(context, "Pending", "$pending", Icons.timelapse_outlined, AppColors.warning)),
              const SizedBox(width: 12),
              Expanded(child: _stat(context, "Approved", "$approved", Icons.verified_outlined, AppColors.success)),
              const SizedBox(width: 12),
              Expanded(child: _stat(context, "Rejected", "$rejected", Icons.block_outlined, AppColors.danger)),
            ],
          ),
          const SizedBox(height: 18),
          Text("Logged in as: ${session.email} (${session.role})", style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 12),

          if (session.role == UserRole.user) ...[
            AppButton(text: "My Leaves (User)", icon: Icons.list_alt_outlined, onPressed: () => Navigator.pushNamed(context, '/userLeaves')),
          ] else ...[
            AppButton(text: "Admin Panel", icon: Icons.admin_panel_settings_outlined, onPressed: () => Navigator.pushNamed(context, '/admin')),
          ],
          const SizedBox(height: 12),
          AppButton(
            text: "Logout",
            icon: Icons.logout_outlined,
            isSecondary: true,
            onPressed: () {
              session.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: AppColors.brandGradient(1),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.30),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(Icons.badge_outlined, size: 40, color: Colors.white),
          SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("Welcome 👋", style: TextStyle(color: Colors.white70)),
              SizedBox(height: 4),
              Text("Leave Management Demo", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
            ]),
          )
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value, IconData icon, Color color) {
    return AppCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.14), shape: BoxShape.circle),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              Text(label, style: TextStyle(color: Colors.grey.shade600)),
            ]),
          ),
        ],
      ),
    );
  }
}
