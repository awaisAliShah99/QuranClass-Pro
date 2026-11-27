enum FeeStatus { paid, unpaid }

class FeeRecord {
  const FeeRecord({
    required this.id,
    required this.studentId,
    required this.month,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int studentId;
  final DateTime month;
  final FeeStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory FeeRecord.fromMap(Map<String, Object?> map) {
    final monthParts = (map['fee_month']! as String)
        .split('-')
        .map(int.parse)
        .toList();
    return FeeRecord(
      id: map['id']! as int,
      studentId: map['student_id']! as int,
      month: DateTime(monthParts[0], monthParts[1]),
      status: FeeStatus.values.byName(map['status']! as String),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']! as int),
    );
  }
}

DateTime monthOnly(DateTime date) => DateTime(date.year, date.month);

String feeMonthKey(DateTime date) {
  final normalized = monthOnly(date);
  final year = normalized.year.toString().padLeft(4, '0');
  final month = normalized.month.toString().padLeft(2, '0');
  return '$year-$month';
}
