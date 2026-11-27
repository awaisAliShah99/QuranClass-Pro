import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';
import 'package:hifaz_tracker/features/students/domain/student.dart';

class AttendanceCountSummary {
  const AttendanceCountSummary({
    required this.present,
    required this.absent,
    required this.leave,
  });

  factory AttendanceCountSummary.fromRecords(Iterable<Attendance> records) {
    var present = 0;
    var absent = 0;
    var leave = 0;
    for (final record in records) {
      switch (record.status) {
        case AttendanceStatus.present:
          present++;
        case AttendanceStatus.absent:
          absent++;
        case AttendanceStatus.leave:
          leave++;
      }
    }
    return AttendanceCountSummary(
      present: present,
      absent: absent,
      leave: leave,
    );
  }

  final int present;
  final int absent;
  final int leave;

  int get markedTotal => present + absent + leave;
  int get percentageDenominator => present + absent;
  double? get attendancePercentage =>
      percentageDenominator == 0 ? null : present / percentageDenominator * 100;
}

class DailyAttendanceEntry {
  const DailyAttendanceEntry({required this.date, required this.status});

  final DateTime date;
  final AttendanceStatus? status;
}

class DailyAttendanceCounts {
  const DailyAttendanceCounts({
    required this.date,
    required this.present,
    required this.absent,
    required this.leave,
  });

  final DateTime date;
  final int present;
  final int absent;
  final int leave;
}

class AttendanceMonthPoint {
  const AttendanceMonthPoint({required this.month, required this.counts});

  final DateTime month;
  final AttendanceCountSummary counts;

  double? get attendancePercentage => counts.attendancePercentage;
}

class StudentAttendanceMetric {
  const StudentAttendanceMetric({required this.student, required this.counts});

  final Student student;
  final AttendanceCountSummary counts;

  double? get attendancePercentage => counts.attendancePercentage;
}

class IndividualAttendanceReport {
  const IndividualAttendanceReport({
    required this.student,
    required this.month,
    required this.counts,
    required this.dailyHistory,
    required this.dailyChart,
    required this.monthlyTrend,
  });

  final Student student;
  final DateTime month;
  final AttendanceCountSummary counts;
  final List<DailyAttendanceEntry> dailyHistory;
  final List<DailyAttendanceCounts> dailyChart;
  final List<AttendanceMonthPoint> monthlyTrend;
}

class OverallAttendanceReport {
  const OverallAttendanceReport({
    required this.month,
    required this.totalStudents,
    required this.counts,
    required this.studentMetrics,
    required this.monthlyTrend,
  });

  static const double lowAttendanceThreshold = 75;

  final DateTime month;
  final int totalStudents;
  final AttendanceCountSummary counts;
  final List<StudentAttendanceMetric> studentMetrics;
  final List<AttendanceMonthPoint> monthlyTrend;

  List<StudentAttendanceMetric> get lowAttendanceStudents => studentMetrics
      .where(
        (metric) =>
            metric.attendancePercentage != null &&
            metric.attendancePercentage! < lowAttendanceThreshold,
      )
      .toList(growable: false);
}

class FeeCountSummary {
  const FeeCountSummary({required this.paid, required this.unpaid});

  final int paid;
  final int unpaid;

  int get total => paid + unpaid;
}

class StudentFeeStatus {
  const StudentFeeStatus({
    required this.student,
    required this.status,
    required this.hasSavedRecord,
  });

  final Student student;
  final FeeStatus status;
  final bool hasSavedRecord;
}

class FeeMonthPoint {
  const FeeMonthPoint({required this.month, required this.counts});

  final DateTime month;
  final FeeCountSummary counts;
}

class MonthlyFeesReport {
  const MonthlyFeesReport({
    required this.month,
    required this.totalStudents,
    required this.counts,
    required this.studentStatuses,
    required this.monthlyTrend,
  });

  final DateTime month;
  final int totalStudents;
  final FeeCountSummary counts;
  final List<StudentFeeStatus> studentStatuses;
  final List<FeeMonthPoint> monthlyTrend;
}

enum ReportChartCategory {
  present,
  absent,
  leave,
  paid,
  unpaid,
  attendancePercentage,
}

class ReportChartSlice {
  const ReportChartSlice({required this.category, required this.value});

  final ReportChartCategory category;
  final int value;
}

class ReportBarEntry {
  const ReportBarEntry({
    required this.label,
    required this.values,
    required this.hasData,
  });

  final String label;
  final Map<ReportChartCategory, double> values;
  final bool hasData;
}

class ReportLineEntry {
  const ReportLineEntry({required this.label, required this.value});

  final String label;
  final double? value;
}

abstract final class ReportChartData {
  static List<ReportChartSlice> attendanceDistribution(
    AttendanceCountSummary counts,
  ) {
    return [
      ReportChartSlice(
        category: ReportChartCategory.present,
        value: counts.present,
      ),
      ReportChartSlice(
        category: ReportChartCategory.absent,
        value: counts.absent,
      ),
      ReportChartSlice(
        category: ReportChartCategory.leave,
        value: counts.leave,
      ),
    ];
  }

  static List<ReportChartSlice> feeDistribution(FeeCountSummary counts) {
    return [
      ReportChartSlice(category: ReportChartCategory.paid, value: counts.paid),
      ReportChartSlice(
        category: ReportChartCategory.unpaid,
        value: counts.unpaid,
      ),
    ];
  }

  static List<ReportBarEntry> individualDailyAttendance(
    IndividualAttendanceReport report,
  ) {
    return [
      for (final day in report.dailyChart)
        ReportBarEntry(
          label: '${day.date.day}',
          hasData: day.present + day.absent + day.leave > 0,
          values: day.present + day.absent + day.leave == 0
              ? const {}
              : {
                  ReportChartCategory.present: day.present.toDouble(),
                  ReportChartCategory.absent: day.absent.toDouble(),
                  ReportChartCategory.leave: day.leave.toDouble(),
                },
        ),
    ];
  }

  static List<ReportLineEntry> individualAttendanceTrend(
    IndividualAttendanceReport report, {
    String Function(DateTime month)? formatMonth,
  }
  ) {
    return [
      for (final point in report.monthlyTrend)
        ReportLineEntry(
          label: formatMonth?.call(point.month) ?? _monthLabel(point.month),
          value: point.attendancePercentage,
        ),
    ];
  }

  static List<ReportBarEntry> classStudentPercentages(
    OverallAttendanceReport report,
  ) {
    return [
      for (final metric in report.studentMetrics)
        ReportBarEntry(
          label: metric.student.name,
          hasData: metric.attendancePercentage != null,
          values: metric.attendancePercentage == null
              ? const {}
              : {
                  ReportChartCategory.attendancePercentage:
                      metric.attendancePercentage!,
                },
        ),
    ];
  }

  static List<ReportLineEntry> classAttendanceTrend(
    OverallAttendanceReport report, {
    String Function(DateTime month)? formatMonth,
  }
  ) {
    return [
      for (final point in report.monthlyTrend)
        ReportLineEntry(
          label: formatMonth?.call(point.month) ?? _monthLabel(point.month),
          value: point.attendancePercentage,
        ),
    ];
  }

  static List<ReportBarEntry> feeMonthComparison(
    MonthlyFeesReport report, {
    String Function(DateTime month)? formatMonth,
  }) {
    return [
      for (final point in report.monthlyTrend)
        ReportBarEntry(
          label: formatMonth?.call(point.month) ?? _monthLabel(point.month),
          hasData: report.totalStudents > 0,
          values: {
            ReportChartCategory.paid: point.counts.paid.toDouble(),
            ReportChartCategory.unpaid: point.counts.unpaid.toDouble(),
          },
        ),
    ];
  }
}

abstract final class ReportCalculator {
  static const int historyMonthCount = 12;

  static DateTime normalizeMonth(DateTime date) =>
      DateTime(date.year, date.month);

  static DateTime historyStart(DateTime endMonth) =>
      DateTime(endMonth.year, endMonth.month - historyMonthCount + 1);

  static List<DateTime> historyMonths(DateTime endMonth) {
    final end = normalizeMonth(endMonth);
    return List<DateTime>.generate(
      historyMonthCount,
      (index) => DateTime(end.year, end.month - historyMonthCount + index + 1),
      growable: false,
    );
  }

  static IndividualAttendanceReport individualAttendance({
    required Student student,
    required DateTime month,
    required Iterable<Attendance> records,
    required DateTime today,
  }) {
    final selectedMonth = normalizeMonth(month);
    final normalizedRecords = records.toList(growable: false);
    final matchingRecords = normalizedRecords
        .where(
          (record) =>
              record.studentId == student.id &&
              record.date.year == selectedMonth.year &&
              record.date.month == selectedMonth.month,
        )
        .toList(growable: false);
    final recordByDay = {
      for (final record in matchingRecords)
        attendanceDateKey(record.date): record,
    };
    final daysInMonth = DateTime(
      selectedMonth.year,
      selectedMonth.month + 1,
      0,
    ).day;
    final lastDay =
        selectedMonth.year == today.year && selectedMonth.month == today.month
        ? today.day
        : daysInMonth;
    final dailyHistory = <DailyAttendanceEntry>[];
    final dailyChart = <DailyAttendanceCounts>[];

    for (var day = 1; day <= lastDay; day++) {
      final date = DateTime(selectedMonth.year, selectedMonth.month, day);
      final record = recordByDay[attendanceDateKey(date)];
      dailyHistory.add(
        DailyAttendanceEntry(date: date, status: record?.status),
      );
      dailyChart.add(
        DailyAttendanceCounts(
          date: date,
          present: record?.status == AttendanceStatus.present ? 1 : 0,
          absent: record?.status == AttendanceStatus.absent ? 1 : 0,
          leave: record?.status == AttendanceStatus.leave ? 1 : 0,
        ),
      );
    }

    final months = historyMonths(today);
    return IndividualAttendanceReport(
      student: student,
      month: selectedMonth,
      counts: AttendanceCountSummary.fromRecords(matchingRecords),
      dailyHistory: List.unmodifiable(dailyHistory),
      dailyChart: List.unmodifiable(dailyChart),
      monthlyTrend: List.unmodifiable([
        for (final historyMonth in months)
          AttendanceMonthPoint(
            month: historyMonth,
            counts: AttendanceCountSummary.fromRecords(
              normalizedRecords.where(
                (record) =>
                    record.studentId == student.id &&
                    record.date.year == historyMonth.year &&
                    record.date.month == historyMonth.month,
              ),
            ),
          ),
      ]),
    );
  }

  static OverallAttendanceReport overallAttendance({
    required List<Student> students,
    required DateTime month,
    required Iterable<Attendance> records,
    required DateTime today,
  }) {
    final selectedMonth = normalizeMonth(month);
    final allRecords = records.toList(growable: false);
    final currentMonthRecords = allRecords.where(
      (record) =>
          record.date.year == selectedMonth.year &&
          record.date.month == selectedMonth.month,
    );
    final months = historyMonths(today);

    return OverallAttendanceReport(
      month: selectedMonth,
      totalStudents: students.length,
      counts: AttendanceCountSummary.fromRecords(currentMonthRecords),
      studentMetrics: List.unmodifiable([
        for (final student in students)
          StudentAttendanceMetric(
            student: student,
            counts: AttendanceCountSummary.fromRecords(
              currentMonthRecords.where(
                (record) => record.studentId == student.id,
              ),
            ),
          ),
      ]),
      monthlyTrend: List.unmodifiable([
        for (final historyMonth in months)
          AttendanceMonthPoint(
            month: historyMonth,
            counts: AttendanceCountSummary.fromRecords(
              allRecords.where(
                (record) =>
                    record.date.year == historyMonth.year &&
                    record.date.month == historyMonth.month,
              ),
            ),
          ),
      ]),
    );
  }

  static MonthlyFeesReport monthlyFees({
    required List<Student> students,
    required DateTime month,
    required Iterable<FeeRecord> records,
    required DateTime today,
  }) {
    final selectedMonth = normalizeMonth(month);
    final allRecords = records.toList(growable: false);
    final months = historyMonths(today);

    FeeCountSummary summaryFor(DateTime targetMonth) {
      final byStudent = {
        for (final record in allRecords)
          if (record.month.year == targetMonth.year &&
              record.month.month == targetMonth.month)
            record.studentId: record.status,
      };
      var paid = 0;
      for (final student in students) {
        if (byStudent[student.id] == FeeStatus.paid) {
          paid++;
        }
      }

      return FeeCountSummary(paid: paid, unpaid: students.length - paid);
    }

    final currentByStudent = {
      for (final record in allRecords)
        if (record.month.year == selectedMonth.year &&
            record.month.month == selectedMonth.month)
          record.studentId: record,
    };
    final counts = summaryFor(selectedMonth);

    return MonthlyFeesReport(
      month: selectedMonth,
      totalStudents: students.length,
      counts: counts,
      studentStatuses: List.unmodifiable([
        for (final student in students)
          StudentFeeStatus(
            student: student,
            status: currentByStudent[student.id]?.status ?? FeeStatus.unpaid,
            hasSavedRecord: currentByStudent.containsKey(student.id),
          ),
      ]),
      monthlyTrend: List.unmodifiable([
        for (final historyMonth in months)
          FeeMonthPoint(month: historyMonth, counts: summaryFor(historyMonth)),
      ]),
    );
  }
}

String _monthLabel(DateTime month) {
  const names = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${names[month.month - 1]} ${month.year % 100}';
}
