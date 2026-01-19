enum LeaveStatus { pending, approved, rejected }

class LeaveModel {
  final String id;
  final String userEmail;
  final String type;
  final String reason;
  final DateTime start;
  final DateTime end;
  final LeaveStatus status;

  final String? decidedBy; // admin email
  final DateTime? decidedAt;
  final String? decisionNote;

  LeaveModel({
    required this.id,
    required this.userEmail,
    required this.type,
    required this.reason,
    required this.start,
    required this.end,
    this.status = LeaveStatus.pending,
    this.decidedBy,
    this.decidedAt,
    this.decisionNote,
  });

  LeaveModel copyWith({
    String? type,
    String? reason,
    DateTime? start,
    DateTime? end,
    LeaveStatus? status,
    String? decidedBy,
    DateTime? decidedAt,
    String? decisionNote,
  }) {
    return LeaveModel(
      id: id,
      userEmail: userEmail,
      type: type ?? this.type,
      reason: reason ?? this.reason,
      start: start ?? this.start,
      end: end ?? this.end,
      status: status ?? this.status,
      decidedBy: decidedBy ?? this.decidedBy,
      decidedAt: decidedAt ?? this.decidedAt,
      decisionNote: decisionNote ?? this.decisionNote,
    );
  }
}
