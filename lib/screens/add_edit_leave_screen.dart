import 'package:flutter/material.dart';
import '../models/leave_model.dart';
import '../theme/app_colors.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';

class AddEditLeaveScreen extends StatefulWidget {
  final String? userEmail;
  final LeaveModel? editing;

  const AddEditLeaveScreen({super.key, this.userEmail, this.editing});

  @override
  State<AddEditLeaveScreen> createState() => _AddEditLeaveScreenState();
}

class _AddEditLeaveScreenState extends State<AddEditLeaveScreen> {
  final formKey = GlobalKey<FormState>();
  String type = "Vacation";
  final reasonCtrl = TextEditingController();
  DateTime? start;
  DateTime? end;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    if (e != null) {
      type = e.type;
      reasonCtrl.text = e.reason;
      start = e.start;
      end = e.end;
    }
  }

  @override
  void dispose() {
    reasonCtrl.dispose();
    super.dispose();
  }

  Future<DateTime?> _pickDate(DateTime? current) async {
    final now = DateTime.now();
    return showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      initialDate: current ?? now,
    );
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;

    if (start == null || end == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select Start and End date")),
      );
      return;
    }
    if (end!.isBefore(start!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("End date must not be before Start date")),
      );
      return;
    }

    final base = widget.editing;
    final leave = (base == null)
        ? LeaveModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            userEmail: widget.userEmail!,
            type: type,
            reason: reasonCtrl.text.trim(),
            start: start!,
            end: end!,
            status: LeaveStatus.pending,
          )
        : base.copyWith(
            type: type,
            reason: reasonCtrl.text.trim(),
            start: start!,
            end: end!,
          );

    Navigator.pop(context, leave);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editing != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Edit Leave" : "New Leave")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _hero(context, isEdit),
          const SizedBox(height: 14),

          AppCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(18),
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    value: type,
                    decoration: const InputDecoration(
                      labelText: "Leave Type",
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(value: "Vacation", child: Text("Vacation")),
                      DropdownMenuItem(value: "Sick", child: Text("Sick")),
                      DropdownMenuItem(value: "Personal", child: Text("Personal")),
                    ],
                    onChanged: (v) => setState(() => type = v ?? "Vacation"),
                    validator: (v) => (v == null || v.isEmpty) ? "Please select leave type" : null,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: reasonCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: "Reason",
                      prefixIcon: Icon(Icons.edit_note_outlined),
                    ),
                    validator: (v) {
                      final s = (v ?? "").trim();
                      if (s.isEmpty) return "Please enter reason";
                      if (s.length < 5) return "Reason must be at least 5 characters";
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _dateBox(
                          label: "Start Date",
                          value: start,
                          onTap: () async {
                            final d = await _pickDate(start);
                            if (d != null) setState(() => start = d);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _dateBox(
                          label: "End Date",
                          value: end,
                          onTap: () async {
                            final d = await _pickDate(end);
                            if (d != null) setState(() => end = d);
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          text: isEdit ? "Save" : "Submit",
                          icon: isEdit ? Icons.save_outlined : Icons.send_outlined,
                          onPressed: submit,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          text: "Cancel",
                          isSecondary: true,
                          icon: Icons.close_outlined,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context, bool isEdit) {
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
            child: Icon(isEdit ? Icons.edit_outlined : Icons.add_task_outlined, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(isEdit ? "Update your request" : "Create a new request",
                  style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 4),
              Text(isEdit ? "Edit Leave Request" : "New Leave Request",
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _dateBox({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    final text = value == null ? "Select" : "${value.year}/${value.month}/${value.day}";
    return GestureDetector(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_month_outlined),
        ),
        child: Text(text),
      ),
    );
  }
}
