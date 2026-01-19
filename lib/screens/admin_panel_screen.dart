import 'package:flutter/material.dart';
import '../controllers/theme_controller.dart';
import '../controllers/session_controller.dart';
import '../data/leave_store.dart';
import '../models/leave_model.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';
import '../widgets/app_button.dart';

class AdminPanelScreen extends StatefulWidget {
  final ThemeController theme;
  final SessionController session;
  final LeaveStore store;

  const AdminPanelScreen({
    super.key,
    required this.theme,
    required this.session,
    required this.store,
  });

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final noteCtrl = TextEditingController();

  @override
  void dispose() {
    noteCtrl.dispose();
    super.dispose();
  }

  Future<String?> _askNote(BuildContext context, String title) async {
    noteCtrl.clear();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: noteCtrl,
          decoration: const InputDecoration(
            labelText: "Note (optional)",
            prefixIcon: Icon(Icons.sticky_note_2_outlined),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Submit")),
        ],
      ),
    );
    if (ok == true) return noteCtrl.text.trim();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final pending = widget.store.pending();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Panel"),
        actions: [
          IconButton(
            icon: Icon(widget.theme.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: widget.theme.toggle,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _hero(context, pending.length),
          const SizedBox(height: 14),

          if (pending.isEmpty)
            AppCard(
              margin: EdgeInsets.zero,
              child: Row(
                children: [
                  Icon(Icons.inbox_outlined, color: Colors.grey.shade500),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "No pending requests right now.",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                ],
              ),
            )
          else
            ...pending.map((l) => _requestCard(context, l)),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context, int count) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: AppColors.brandGradient(1),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.28),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.admin_panel_settings_outlined, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("Review & submit decisions", style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 4),
              Text("Pending: $count",
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _requestCard(BuildContext context, LeaveModel l) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.warning.withOpacity(0.14),
                ),
                child: const Icon(Icons.pending_actions_outlined, color: AppColors.warning),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.type, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 2),
                  Text(l.userEmail, style: TextStyle(color: Colors.grey.shade600)),
                ]),
              ),
              _pill("Pending", AppColors.warning),
            ],
          ),
          const SizedBox(height: 10),
          Text(l.reason, style: TextStyle(color: Colors.grey.shade700)),
          const SizedBox(height: 10),
          Text(
            "${l.start.year}/${l.start.month}/${l.start.day} - ${l.end.year}/${l.end.month}/${l.end.day}",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: "Approve",
                  icon: Icons.check_circle_outline,
                  onPressed: () async {
                    final note = await _askNote(context, "Approve note");
                    if (note == null) return;
                    widget.store.decide(
                      id: l.id,
                      status: LeaveStatus.approved,
                      adminEmail: widget.session.email!,
                      note: note.isEmpty ? "Approved" : note,
                    );
                    if (mounted) setState(() {});
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  text: "Reject",
                  icon: Icons.cancel_outlined,
                  isSecondary: true,
                  onPressed: () async {
                    final note = await _askNote(context, "Reject note");
                    if (note == null) return;
                    widget.store.decide(
                      id: l.id,
                      status: LeaveStatus.rejected,
                      adminEmail: widget.session.email!,
                      note: note.isEmpty ? "Rejected" : note,
                    );
                    if (mounted) setState(() {});
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: color.withOpacity(0.14),
      ),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
    );
  }
}
