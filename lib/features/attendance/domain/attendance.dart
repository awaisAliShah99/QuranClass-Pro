enum AttendanceStatus { present, absent, leave }

class Attendance {
  const Attendance({
    required this.id,
    required this.studentId,
    required this.date,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int studentId;
  final DateTime date;
  final AttendanceStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Attendance.fromMap(Map<String, Object?> map) {
    final dateParts = (map['attendance_date']! as String)
        .split('-')
        .map(int.parse)
        .toList();
    return Attendance(
      id: map['id']! as int,
      studentId: map['student_id']! as int,
      date: DateTime(dateParts[0], dateParts[1], dateParts[2]),
      status: AttendanceStatus.values.byName(map['status']! as String),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']! as int),
    );
  }
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String attendanceDateKey(DateTime date) {
  final normalized = dateOnly(date);
  final year = normalized.year.toString().padLeft(4, '0');
  final month = normalized.month.toString().padLeft(2, '0');
  final day = normalized.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
