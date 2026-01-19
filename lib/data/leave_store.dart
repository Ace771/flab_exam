import 'package:flutter/material.dart';
import '../models/leave_model.dart';

class LeaveStore extends ChangeNotifier {
  final List<LeaveModel> _leaves = [
    LeaveModel(
      id: "L1",
      userEmail: "user@hr.com",
      type: "Vacation",
      reason: "Family trip",
      start: DateTime.now(),
      end: DateTime.now().add(const Duration(days: 2)),
      status: LeaveStatus.approved,
      decidedBy: "admin@hr.com",
      decidedAt: DateTime.now().subtract(const Duration(days: 1)),
      decisionNote: "OK",
    ),
    LeaveModel(
      id: "L2",
      userEmail: "user@hr.com",
      type: "Sick",
      reason: "Flu and fever",
      start: DateTime.now(),
      end: DateTime.now().add(const Duration(days: 1)),
      status: LeaveStatus.pending,
    ),
  ];

  List<LeaveModel> get all => List.unmodifiable(_leaves);

  List<LeaveModel> byUser(String email) =>
      _leaves.where((x) => x.userEmail == email).toList();

  List<LeaveModel> pending() =>
      _leaves.where((x) => x.status == LeaveStatus.pending).toList();

  int countStatus(LeaveStatus s) => _leaves.where((x) => x.status == s).length;

  void addLeave(LeaveModel leave) {
    _leaves.insert(0, leave);
    notifyListeners();
  }

  void updateLeave(LeaveModel updated) {
    final i = _leaves.indexWhere((x) => x.id == updated.id);
    if (i == -1) return;
    _leaves[i] = updated;
    notifyListeners();
  }

  void deleteLeave(String id) {
    _leaves.removeWhere((x) => x.id == id);
    notifyListeners();
  }

  void decide({
    required String id,
    required LeaveStatus status,
    required String adminEmail,
    String? note,
  }) {
    final i = _leaves.indexWhere((x) => x.id == id);
    if (i == -1) return;
    _leaves[i] = _leaves[i].copyWith(
      status: status,
      decidedBy: adminEmail,
      decidedAt: DateTime.now(),
      decisionNote: note,
    );
    notifyListeners();
  }

  void reorder(int oldIndex, int newIndex, List<LeaveModel> currentVisible) {
    // allow reorder only when currentVisible == full visible mapping (no filter/search)
    if (newIndex > oldIndex) newIndex--;
    final item = _leaves.removeAt(oldIndex);
    _leaves.insert(newIndex, item);
    notifyListeners();
  }
}
