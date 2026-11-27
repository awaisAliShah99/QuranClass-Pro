import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';
import 'package:hifaz_tracker/features/reports/domain/report_models.dart';

typedef PdfSaveHandler = Future<Uri?> Function({
  required String fileName,
  required Uint8List bytes,
});

typedef PdfShareHandler = Future<ShareResult> Function({
  required String fileName,
  required Uint8List bytes,
});

class ReportPdfService {
  ReportPdfService({PdfSaveHandler? saveHandler, PdfShareHandler? shareHandler})
    : _saveHandler = saveHandler ?? _saveWithPicker,
      _shareHandler = shareHandler ?? _shareWithSystem;

  final PdfSaveHandler _saveHandler;
  final PdfShareHandler _shareHandler;

  Future<Uint8List> buildAttendancePdf(
    IndividualAttendanceReport report,
  ) async {
    final document = pw.Document();
    final monthLabel = _monthLabel(report.month);
    final counts = report.counts;
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text(
            'Monthly Attendance Report',
            style: pw.Theme.of(context).defaultTextStyle
                .copyWith(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Student: ${report.student.name}'),
          pw.Text('Month: $monthLabel'),
          pw.SizedBox(height: 12),
          _summaryTable([
            ['Present', '${counts.present}'],
            ['Absent', '${counts.absent}'],
            ['Leave', '${counts.leave}'],
            [
              'Attendance',
              counts.attendancePercentage == null
                  ? 'N/A'
                  : '${counts.attendancePercentage!.toStringAsFixed(1)}%',
            ],
          ]),
          pw.SizedBox(height: 16),
          pw.Text('Monthly attendance distribution'),
          _attendancePie(counts),
          pw.SizedBox(height: 12),
          pw.Text('Daily attendance counts'),
          _attendanceDailyBars(
            ReportChartData.individualDailyAttendance(report),
          ),
          pw.SizedBox(height: 12),
          pw.Text('Attendance percentage trend - last 12 months'),
          _attendanceTrend(ReportChartData.individualAttendanceTrend(report)),
          pw.SizedBox(height: 16),
          pw.Text('Date-wise attendance'),
          pw.SizedBox(height: 6),
          _attendanceHistoryTable(report.dailyHistory),
        ],
      ),
    );
    return document.save();
  }

  Future<Uint8List> buildFeesPdf(MonthlyFeesReport report) async {
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text(
            'Monthly Fees Report',
            style: pw.Theme.of(context).defaultTextStyle
                .copyWith(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Month: ${_monthLabel(report.month)}'),
          pw.Text('Total students: ${report.totalStudents}'),
          pw.SizedBox(height: 12),
          _summaryTable([
            ['Paid', '${report.counts.paid}'],
            ['Unpaid', '${report.counts.unpaid}'],
          ]),
          pw.SizedBox(height: 16),
          pw.Text('Paid and Unpaid students'),
          _feePie(report.counts),
          pw.SizedBox(height: 12),
          pw.Text('Recent 12-month comparison'),
          _feeMonthlyBars(ReportChartData.feeMonthComparison(report)),
          pw.SizedBox(height: 16),
          pw.Text('Student-wise status'),
          pw.SizedBox(height: 6),
          _feeStatusesTable(report.studentStatuses),
        ],
      ),
    );
    return document.save();
  }

  Future<Uri?> saveAttendancePdf(IndividualAttendanceReport report) async {
    final bytes = await buildAttendancePdf(report);
    return _saveHandler(fileName: _attendanceFileName(report), bytes: bytes);
  }

  Future<ShareResult> shareAttendancePdf(
    IndividualAttendanceReport report,
  ) async {
    final bytes = await buildAttendancePdf(report);
    return _shareHandler(fileName: _attendanceFileName(report), bytes: bytes);
  }

  Future<Uri?> saveFeesPdf(MonthlyFeesReport report) async {
    final bytes = await buildFeesPdf(report);
    return _saveHandler(
      fileName: 'fees_${_monthKey(report.month)}.pdf',
      bytes: bytes,
    );
  }

  Future<ShareResult> shareFeesPdf(MonthlyFeesReport report) async {
    final bytes = await buildFeesPdf(report);
    return _shareHandler(
      fileName: 'fees_${_monthKey(report.month)}.pdf',
      bytes: bytes,
    );
  }
}

Future<Uri?> _saveWithPicker({
  required String fileName,
  required Uint8List bytes,
}) {
  return FilePicker.saveFile(
    fileName: fileName,
    bytes: bytes,
    mimeType: 'application/pdf',
    dialogTitle: 'Save PDF report',
  );
}

Future<ShareResult> _shareWithSystem({
  required String fileName,
  required Uint8List bytes,
}) {
  return SharePlus.instance.share(
    ShareParams(
      title: fileName,
      subject: fileName,
      files: [
        XFile.fromData(bytes, name: fileName, mimeType: 'application/pdf'),
      ],
      fileNameOverrides: [fileName],
    ),
  );
}

pw.Widget _attendancePie(AttendanceCountSummary counts) {
  final slices = ReportChartData.attendanceDistribution(counts);
  if (counts.markedTotal == 0) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 24),
      child: pw.Text('No attendance data for this month.'),
    );
  }
  return pw.SizedBox(
    height: 170,
    child: pw.Chart(
      grid: pw.PieGrid(),
      datasets: [
        for (final slice in slices)
          if (slice.value > 0)
            pw.PieDataSet(
              value: slice.value,
              legend: _categoryName(slice.category),
              color: _pdfColor(slice.category),
              innerRadius: 28,
              legendPosition: pw.PieLegendPosition.auto,
            ),
      ],
    ),
  );
}

pw.Widget _attendanceDailyBars(List<ReportBarEntry> entries) {
  if (!entries.any((entry) => entry.hasData)) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 24),
      child: pw.Text('No marked attendance days.'),
    );
  }
  final maxValue = entries.fold<double>(
    1,
    (max, entry) => entry.values.values.fold<double>(
      max,
      (currentMax, value) => value > currentMax ? value : currentMax,
    ),
  );
  final axisMax = maxValue < 2 ? 2 : maxValue.ceil();
  final dayLabels = [
    for (var index = 0; index < entries.length; index++)
      index % 5 == 0 || index == entries.length - 1 ? entries[index].label : '',
  ];
  if (dayLabels.length == 1) {
    dayLabels.add('');
  }
  final xAxis = pw.FixedAxis.fromStrings(dayLabels);
  final yAxis = pw.FixedAxis<int>([0, axisMax]);
  return pw.SizedBox(
    height: 175,
    child: pw.Chart(
      grid: pw.CartesianGrid(xAxis: xAxis, yAxis: yAxis),
      datasets: [
        _attendanceBars(
          entries,
          ReportChartCategory.present,
          'Present',
          PdfColors.teal,
          -3,
        ),
        _attendanceBars(
          entries,
          ReportChartCategory.absent,
          'Absent',
          PdfColors.red,
          0,
        ),
        _attendanceBars(
          entries,
          ReportChartCategory.leave,
          'Leave',
          PdfColors.orange,
          3,
        ),
      ],
    ),
  );
}

pw.BarDataSet<pw.PointChartValue> _attendanceBars(
  List<ReportBarEntry> entries,
  ReportChartCategory category,
  String label,
  PdfColor color,
  double offset,
) {
  return pw.BarDataSet<pw.PointChartValue>(
    legend: label,
    color: color,
    width: 2,
    offset: offset,
    data: [
      for (var index = 0; index < entries.length; index++)
        pw.PointChartValue(
          index.toDouble(),
          entries[index].values[category] ?? 0,
        ),
    ],
  );
}

pw.Widget _attendanceTrend(List<ReportLineEntry> points) {
  final segments = <List<pw.PointChartValue>>[];
  var currentSegment = <pw.PointChartValue>[];
  for (var index = 0; index < points.length; index++) {
    final percentage = points[index].value;
    if (percentage == null) {
      if (currentSegment.isNotEmpty) {
        segments.add(currentSegment);
        currentSegment = [];
      }
    } else {
      currentSegment.add(pw.PointChartValue(index.toDouble(), percentage));
    }
  }
  if (currentSegment.isNotEmpty) {
    segments.add(currentSegment);
  }
  if (segments.isEmpty) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 24),
      child: pw.Text('No attendance percentage history.'),
    );
  }
  return pw.SizedBox(
    height: 175,
    child: pw.Chart(
      grid: pw.CartesianGrid(
        xAxis: pw.FixedAxis.fromStrings([
          for (final point in points) point.label,
        ]),
        yAxis: pw.FixedAxis<int>([0, 25, 50, 75, 100]),
      ),
      datasets: [
        for (var index = 0; index < segments.length; index++)
          pw.LineDataSet<pw.PointChartValue>(
            data: segments[index],
            color: PdfColors.teal,
            legend: index == 0 ? 'Attendance %' : null,
            drawPoints: true,
          ),
      ],
    ),
  );
}

pw.Widget _feePie(FeeCountSummary counts) {
  if (counts.total == 0) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 24),
      child: pw.Text('No students to report.'),
    );
  }
  return pw.SizedBox(
    height: 170,
    child: pw.Chart(
      grid: pw.PieGrid(),
      datasets: [
        if (counts.paid > 0)
          pw.PieDataSet(
            value: counts.paid,
            legend: 'Paid',
            color: PdfColors.teal,
            innerRadius: 28,
          ),
        if (counts.unpaid > 0)
          pw.PieDataSet(
            value: counts.unpaid,
            legend: 'Unpaid',
            color: PdfColors.red,
            innerRadius: 28,
          ),
      ],
    ),
  );
}

pw.Widget _feeMonthlyBars(List<ReportBarEntry> points) {
  if (!points.any((point) => point.hasData)) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 24),
      child: pw.Text('No students to compare.'),
    );
  }
  final maxCount = points.fold<double>(
    1,
    (max, point) => point.values.values.fold<double>(
      max,
      (currentMax, value) => value > currentMax ? value : currentMax,
    ),
  );
  final axisMax = maxCount < 2 ? 2 : maxCount.ceil();
  return pw.SizedBox(
    height: 175,
    child: pw.Chart(
      grid: pw.CartesianGrid(
        xAxis: pw.FixedAxis.fromStrings([
          for (final point in points) point.label,
        ]),
        yAxis: pw.FixedAxis<int>([0, axisMax]),
      ),
      datasets: [
        pw.BarDataSet<pw.PointChartValue>(
          legend: 'Paid',
          color: PdfColors.teal,
          width: 2,
          offset: -3,
          data: [
            for (var index = 0; index < points.length; index++)
              pw.PointChartValue(
                index.toDouble(),
                points[index].values[ReportChartCategory.paid] ?? 0,
              ),
          ],
        ),
        pw.BarDataSet<pw.PointChartValue>(
          legend: 'Unpaid',
          color: PdfColors.red,
          width: 2,
          offset: 3,
          data: [
            for (var index = 0; index < points.length; index++)
              pw.PointChartValue(
                index.toDouble(),
                points[index].values[ReportChartCategory.unpaid] ?? 0,
              ),
          ],
        ),
      ],
    ),
  );
}

pw.Widget _summaryTable(List<List<String>> rows) {
  return pw.Table(
    border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
    children: [
      for (final row in rows)
        pw.TableRow(
          children: [
            for (final value in row)
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text(value),
              ),
          ],
        ),
    ],
  );
}

pw.Widget _attendanceHistoryTable(List<DailyAttendanceEntry> entries) {
  return pw.Table(
    border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
    columnWidths: {
      0: const pw.FlexColumnWidth(2),
      1: const pw.FlexColumnWidth(1),
    },
    children: [
      _tableHeader(['Date', 'Status']),
      for (final entry in entries)
        pw.TableRow(
          children: [
            _tableCell(_dateLabel(entry.date)),
            _tableCell(
              entry.status == null
                  ? 'Unmarked'
                  : _attendanceStatus(entry.status!),
            ),
          ],
        ),
    ],
  );
}

pw.Widget _feeStatusesTable(List<StudentFeeStatus> statuses) {
  return pw.Table(
    border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
    columnWidths: {
      0: const pw.FlexColumnWidth(2),
      1: const pw.FlexColumnWidth(1),
    },
    children: [
      _tableHeader(['Student', 'Status']),
      for (final status in statuses)
        pw.TableRow(
          children: [
            _tableCell(status.student.name),
            _tableCell(status.status == FeeStatus.paid ? 'Paid' : 'Unpaid'),
          ],
        ),
    ],
  );
}

pw.TableRow _tableHeader(List<String> labels) {
  return pw.TableRow(
    decoration: const pw.BoxDecoration(color: PdfColors.grey300),
    children: [
      for (final label in labels)
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(
            label,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ),
    ],
  );
}

pw.Widget _tableCell(String text) =>
    pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(text));

PdfColor _pdfColor(ReportChartCategory category) => switch (category) {
  ReportChartCategory.present ||
  ReportChartCategory.paid ||
  ReportChartCategory.attendancePercentage => PdfColors.teal,
  ReportChartCategory.absent || ReportChartCategory.unpaid => PdfColors.red,
  ReportChartCategory.leave => PdfColors.orange,
};

String _categoryName(ReportChartCategory category) => switch (category) {
  ReportChartCategory.present => 'Present',
  ReportChartCategory.absent => 'Absent',
  ReportChartCategory.leave => 'Leave',
  ReportChartCategory.paid => 'Paid',
  ReportChartCategory.unpaid => 'Unpaid',
  ReportChartCategory.attendancePercentage => 'Attendance',
};

String _attendanceStatus(AttendanceStatus status) => switch (status) {
  AttendanceStatus.present => 'Present',
  AttendanceStatus.absent => 'Absent',
  AttendanceStatus.leave => 'Leave',
};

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
  return '${names[month.month - 1]} ${month.year}';
}

String _monthKey(DateTime month) =>
    '${month.year.toString().padLeft(4, '0')}-'
    '${month.month.toString().padLeft(2, '0')}';

String _dateLabel(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

String _attendanceFileName(IndividualAttendanceReport report) {
  final safeName = report.student.name
      .trim()
      .replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  final studentName = safeName.isEmpty ? 'student' : safeName;
  return 'attendance_${studentName}_${_monthKey(report.month)}.pdf';
}
