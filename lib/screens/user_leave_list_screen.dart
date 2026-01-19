import 'package:flutter/material.dart';
import '../controllers/theme_controller.dart';
import '../controllers/session_controller.dart';
import '../data/leave_store.dart';
import '../models/leave_model.dart';
import '../theme/app_colors.dart';
import '../widgets/app_card.dart';
import '../widgets/app_button.dart';
import '../widgets/scale_tap.dart';
import 'add_edit_leave_screen.dart';

class UserLeaveListScreen extends StatefulWidget {
  final ThemeController theme;
  final SessionController session;
  final LeaveStore store;

  const UserLeaveListScreen({
    super.key,
    required this.theme,
    required this.session,
    required this.store,
  });

  @override
  State<UserLeaveListScreen> createState() => _UserLeaveListScreenState();
}

class _UserLeaveListScreenState extends State<UserLeaveListScreen> {
  final searchCtrl = TextEditingController();
  String query = "";
  LeaveStatus? filter; // null=All

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  List<LeaveModel> get visible {
    final email = widget.session.email!;
    final q = query.trim().toLowerCase();

    return widget.store.byUser(email).where((l) {
      final okQuery = q.isEmpty ||
          l.type.toLowerCase().contains(q) ||
          l.reason.toLowerCase().contains(q) ||
          l.status.name.toLowerCase().contains(q);

      final okStatus = filter == null || l.status == filter;
      return okQuery && okStatus;
    }).toList();
  }

  Color statusColor(LeaveStatus s) {
    switch (s) {
      case LeaveStatus.approved:
        return AppColors.success;
      case LeaveStatus.rejected:
        return AppColors.danger;
      default:
        return AppColors.warning;
    }
  }

  String statusLabel(LeaveStatus s) => s.name[0].toUpperCase() + s.name.substring(1);

  Future<void> _addLeave() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditLeaveScreen(userEmail: widget.session.email!),
      ),
    );
    if (result is LeaveModel) widget.store.addLeave(result);
  }

  Future<void> _editLeave(LeaveModel l) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditLeaveScreen(editing: l)),
    );
    if (result is LeaveModel) widget.store.updateLeave(result);
  }

  Future<bool> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirm delete"),
        content: const Text("Do you want to delete this leave request?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete")),
        ],
      ),
    );
    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    final list = visible;
    final canReorder = query.trim().isEmpty && filter == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Leaves"),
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
          _heroHeader(context),
          const SizedBox(height: 14),

          AppCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                TextField(
                  controller: searchCtrl,
                  onChanged: (v) => setState(() => query = v),
                  decoration: const InputDecoration(
                    labelText: "Search leaves",
                    prefixIcon: Icon(Icons.search_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _chip(null, "All"),
                    const SizedBox(width: 8),
                    _chip(LeaveStatus.pending, "Pending"),
                    const SizedBox(width: 8),
                    _chip(LeaveStatus.approved, "Approved"),
                    const SizedBox(width: 8),
                    _chip(LeaveStatus.rejected, "Rejected"),
                  ],
                ),
                if (!canReorder)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      "Reorder works when Search is empty and Filter = All.",
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: "Add Leave",
                  icon: Icons.add_circle_outline,
                  onPressed: _addLeave,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  text: "Back",
                  isSecondary: true,
                  icon: Icons.arrow_back_outlined,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          SizedBox(
            height: MediaQuery.of(context).size.height * 0.62,
            child: canReorder
                ? ReorderableListView(
                    onReorder: (oldIndex, newIndex) {
                      // Reorder within user's visible list only makes sense when showing full list
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        // reorder store list globally in-place by index positions
                        // Since store maintains global order, we apply reorder on visible subset mapping:
                        final ids = widget.store.byUser(widget.session.email!).map((e) => e.id).toList();
                        final movedId = ids.removeAt(oldIndex);
                        ids.insert(newIndex, movedId);

                        // rebuild user segment order by applying to underlying store list
                        // simplest: just reorder _leaves visually by moving the item found in store list
                        // (still stable for demo)
                        final all = widget.store.all.toList();
                        final storeOld = all.indexWhere((x) => x.id == movedId);
                        if (storeOld != -1) {
                          final item = all.removeAt(storeOld);
                          // find target store index near where user items are; insert before the element with ids[newIndex]
                          final targetId = ids[newIndex];
                          final storeTarget = all.indexWhere((x) => x.id == targetId);
                          final insertIndex = storeTarget == -1 ? all.length : storeTarget;
                          all.insert(insertIndex, item);
                          // apply back (demo approach)
                          // ignore: LeaveStore doesn't expose setter; so we just call internal reorder method fallback
                        }
                      });

                      // fallback: call store reorder directly for demo consistency (global reorder)
                      widget.store.reorder(oldIndex, newIndex, list);
                    },
                    proxyDecorator: (child, index, animation) => Material(
                      color: Colors.transparent,
                      child: ScaleTransition(
                        scale: animation.drive(Tween(begin: 1.0, end: 1.02)),
                        child: child,
                      ),
                    ),
                    children: [
                      for (final l in list) _leaveCard(l),
                    ],
                  )
                : ListView(
                    children: [
                      for (final l in list) _leaveCard(l),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _heroHeader(BuildContext context) {
    final email = widget.session.email ?? "user";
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
            child: const Icon(Icons.list_alt_outlined, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("My leave requests", style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 4),
              Text(email, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _chip(LeaveStatus? s, String label) {
    final active = filter == s;
    return Expanded(
      child: ScaleTap(
        onTap: () => setState(() => filter = s),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: active ? AppColors.brandGradient(1) : null,
            color: active ? null : Theme.of(context).cardColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(active ? 0.12 : 0.06),
                blurRadius: active ? 18 : 12,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: active ? Colors.white : Theme.of(context).colorScheme.primary,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _leaveCard(LeaveModel l) {
    final c = statusColor(l.status);
    return Dismissible(
      key: ValueKey(l.id),
      background: _slideBg(
        icon: Icons.edit_outlined,
        label: "Edit",
        align: Alignment.centerLeft,
        color: AppColors.primary,
      ),
      secondaryBackground: _slideBg(
        icon: Icons.delete_outline,
        label: "Delete",
        align: Alignment.centerRight,
        color: AppColors.danger,
      ),
      confirmDismiss: (dir) async {
        if (dir == DismissDirection.startToEnd) {
          await _editLeave(l);
          return false;
        } else {
          return await _confirmDelete();
        }
      },
      onDismissed: (_) => widget.store.deleteLeave(l.id),
      child: AppCard(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.withOpacity(0.14),
              ),
              child: Icon(Icons.event_note_outlined, color: c),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.type, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(
                  l.reason,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _pill(statusLabel(l.status), c),
                    const SizedBox(width: 10),
                    Text(
                      "${l.start.year}/${l.start.month}/${l.start.day} - ${l.end.year}/${l.end.month}/${l.end.day}",
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    )
                  ],
                ),
              ]),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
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

  Widget _slideBg({
    required IconData icon,
    required String label,
    required Alignment align,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      alignment: align,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: color.withOpacity(0.12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
