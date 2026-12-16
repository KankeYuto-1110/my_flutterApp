class Assignment {
  Assignment({
    required this.subject,
    required this.title,
    required this.dueAt,
    required this.description,
    required this.submission,
    required this.memo,
    this.isCompleted = false,
  });

  final String subject;
  final String title;
  final DateTime dueAt;
  final String description;
  final String submission;
  final String memo;
  bool isCompleted;

  AssignmentStatus statusAt(DateTime now) {
    if (isCompleted) return AssignmentStatus.completed;
    if (dueAt.isBefore(now)) return AssignmentStatus.overdue;
    if (dueAt.difference(now) <= const Duration(hours: 72)) {
      return AssignmentStatus.dueSoon;
    }
    return AssignmentStatus.incomplete;
  }

  String get formattedDeadline {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${dueAt.year}年${dueAt.month}月${dueAt.day}日 '
        '${two(dueAt.hour)}:${two(dueAt.minute)}';
  }
}

enum AssignmentStatus { overdue, dueSoon, incomplete, completed }
