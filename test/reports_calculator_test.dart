import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';
import 'package:hifaz_tracker/features/reports/domain/report_models.dart';
import 'package:hifaz_tracker/features/students/domain/student.dart';

void main() {
  final today = DateTime(2026, 11, 27);
  final firstStudent = _student(1, 'Ali');
  final secondStudent = _student(2, 'Usman');
  final thirdStudent = _student(3, 'Hassan');

  test('individual summary excludes Leave and Unmarked dates', () {
    final report = ReportCalculator.individualAttendance(
      student: firstStudent,
      month: DateTime(2026, 11),
      today: today,
      records: [
        _attendance(1, 1, DateTime(2026, 11, 2), AttendanceStatus.present),
        _attendance(2, 1, DateTime(2026, 11, 3), AttendanceStatus.present),
        _attendance(3, 1, DateTime(2026, 11, 4), AttendanceStatus.absent),
        _attendance(4, 1, DateTime(2026, 11, 5), AttendanceStatus.leave),
      ],
    );

    expect(report.counts.present, 2);
    expect(report.counts.absent, 1);
    expect(report.counts.leave, 1);
    expect(report.counts.attendancePercentage, closeTo(66.6667, 0.001));
    expect(report.dailyHistory, hasLength(27));
    expect(report.dailyHistory[0].status, isNull);
    expect(report.dailyHistory[4].status, AttendanceStatus.leave);
    expect(report.dailyChart[0].present, 0);
    final dailyBars = ReportChartData.individualDailyAttendance(report);
    expect(dailyBars, hasLength(27));
    expect(dailyBars[0].hasData, isFalse);
    expect(dailyBars[1].values[ReportChartCategory.present], 1);
    expect(ReportChartData.individualAttendanceTrend(report), hasLength(12));
    expect(
      ReportChartData.attendanceDistribution(report.counts).map((e) => e.value),
      [2, 1, 1],
    );
  });

  test('zero marked days has no percentage and history spans 12 months', () {
    final report = ReportCalculator.individualAttendance(
      student: firstStudent,
      month: DateTime(2026, 11),
      today: today,
      records: [
        _attendance(1, 1, DateTime(2026, 11, 1), AttendanceStatus.leave),
      ],
    );

    expect(report.counts.attendancePercentage, isNull);
    expect(report.monthlyTrend, hasLength(12));
    expect(report.monthlyTrend.first.month, DateTime(2025, 12));
    expect(report.monthlyTrend.last.month, DateTime(2026, 11));
    expect(report.monthlyTrend.first.attendancePercentage, isNull);
    expect(report.dailyHistory, hasLength(27));
  });

  test('daily history respects leap February and stops at today', () {
    final historic = ReportCalculator.individualAttendance(
      student: firstStudent,
      month: DateTime(2024, 2),
      today: today,
      records: const [],
    );
    final current = ReportCalculator.individualAttendance(
      student: firstStudent,
      month: DateTime(2026, 11),
      today: today,
      records: const [],
    );

    expect(historic.dailyHistory, hasLength(29));
    expect(current.dailyHistory, hasLength(27));
  });

  test(
    'overall totals and student percentages use explicit attendance only',
    () {
      final report = ReportCalculator.overallAttendance(
        students: [firstStudent, secondStudent, thirdStudent],
        month: DateTime(2026, 11),
        today: today,
        records: [
          _attendance(1, 1, DateTime(2026, 11, 1), AttendanceStatus.present),
          _attendance(2, 1, DateTime(2026, 11, 2), AttendanceStatus.present),
          _attendance(3, 1, DateTime(2026, 11, 3), AttendanceStatus.present),
          _attendance(4, 1, DateTime(2026, 11, 4), AttendanceStatus.absent),
          _attendance(5, 2, DateTime(2026, 11, 1), AttendanceStatus.absent),
          _attendance(6, 2, DateTime(2026, 11, 2), AttendanceStatus.leave),
        ],
      );

      expect(report.totalStudents, 3);
      expect(report.counts.present, 3);
      expect(report.counts.absent, 2);
      expect(report.counts.leave, 1);
      expect(report.studentMetrics[0].attendancePercentage, 75);
      expect(report.studentMetrics[1].attendancePercentage, 0);
      expect(report.studentMetrics[2].attendancePercentage, isNull);
      expect(report.lowAttendanceStudents.map((metric) => metric.student.id), [
        2,
      ]);
      final studentBars = ReportChartData.classStudentPercentages(report);
      expect(studentBars.map((entry) => entry.hasData), [true, true, false]);
      expect(
        studentBars[0].values[ReportChartCategory.attendancePercentage],
        75,
      );
      expect(report.monthlyTrend, hasLength(12));
      expect(ReportChartData.classAttendanceTrend(report), hasLength(12));
    },
  );

  test('fees include missing selected-month records as Unpaid', () {
    final report = ReportCalculator.monthlyFees(
      students: [firstStudent, secondStudent, thirdStudent],
      month: DateTime(2026, 11),
      today: today,
      records: [
        _fee(1, 1, DateTime(2026, 11), FeeStatus.paid),
        _fee(2, 2, DateTime(2026, 11), FeeStatus.unpaid),
        _fee(3, 1, DateTime(2026, 10), FeeStatus.unpaid),
      ],
    );

    expect(report.totalStudents, 3);
    expect(report.counts.paid, 1);
    expect(report.counts.unpaid, 2);
    expect(report.studentStatuses.map((status) => status.status), [
      FeeStatus.paid,
      FeeStatus.unpaid,
      FeeStatus.unpaid,
    ]);
    expect(report.studentStatuses.map((status) => status.hasSavedRecord), [
      true,
      true,
      false,
    ]);
    expect(report.monthlyTrend, hasLength(12));
    expect(report.monthlyTrend.first.counts.unpaid, 3);
    final feeBars = ReportChartData.feeMonthComparison(report);
    expect(feeBars, hasLength(12));
    expect(feeBars.last.values[ReportChartCategory.paid], 1);
    expect(feeBars.first.values[ReportChartCategory.unpaid], 3);
    expect(ReportChartData.feeDistribution(report.counts).map((e) => e.value), [
      1,
      2,
    ]);
  });
}

Student _student(int id, String name) {
  final date = DateTime(2026, 1, 1);
  return Student(id: id, name: name, createdAt: date, updatedAt: date);
}

Attendance _attendance(
  int id,
  int studentId,
  DateTime date,
  AttendanceStatus status,
) {
  return Attendance(
    id: id,
    studentId: studentId,
    date: date,
    status: status,
    createdAt: date,
    updatedAt: date,
  );
}

FeeRecord _fee(int id, int studentId, DateTime month, FeeStatus status) {
  return FeeRecord(
    id: id,
    studentId: studentId,
    month: month,
    status: status,
    createdAt: month,
    updatedAt: month,
  );
}
