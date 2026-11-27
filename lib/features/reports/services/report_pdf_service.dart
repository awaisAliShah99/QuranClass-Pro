import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';
import 'package:hifaz_tracker/features/reports/domain/report_models.dart';
import 'package:hifaz_tracker/l10n/app_localizations.dart';

typedef PdfSaveHandler = Future<Uri?> Function({
  required String fileName,
  required Uint8List bytes,
  required String dialogTitle,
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
    IndividualAttendanceReport report, {
    Locale locale = const Locale('en'),
  }) async {
    final localizations = lookupAppLocalizations(locale);
    final document = pw.Document();
    final pageTheme = await _pageTheme(locale);
    final monthLabel = _monthLabel(localizations, report.month);
    final counts = report.counts;
    document.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        build: (context) => [
          pw.Text(
            localizations.monthlyAttendanceReport,
            style: pw.Theme.of(context).defaultTextStyle
                .copyWith(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text(localizations.reportStudent(report.student.name)),
          pw.Text(localizations.reportMonth(monthLabel)),
          pw.SizedBox(height: 12),
          _summaryTable([
            [localizations.present, '${counts.present}'],
            [localizations.absent, '${counts.absent}'],
            [localizations.leave, '${counts.leave}'],
            [
              localizations.attendanceLabel,
              counts.attendancePercentage == null
                  ? localizations.nA
                  : '${counts.attendancePercentage!.toStringAsFixed(1)}%',
            ],
          ]),
          pw.SizedBox(height: 16),
          pw.Text(localizations.monthlyAttendanceDistribution),
          _attendancePie(counts, localizations),
          pw.SizedBox(height: 12),
          pw.Text(localizations.dailyAttendanceLabel),
          _attendanceDailyBars(
            ReportChartData.individualDailyAttendance(report),
            localizations,
          ),
          pw.SizedBox(height: 12),
          pw.Text(localizations.attendancePercentageTrend),
          _attendanceTrend(
            ReportChartData.individualAttendanceTrend(
              report,
              formatMonth: (month) => _monthLabel(localizations, month),
            ),
            localizations,
          ),
          pw.SizedBox(height: 16),
          pw.Text(localizations.dateWiseAttendance),
          pw.SizedBox(height: 6),
          _attendanceHistoryTable(report.dailyHistory, localizations),
        ],
      ),
    );
    return document.save();
  }

  Future<Uint8List> buildFeesPdf(
    MonthlyFeesReport report, {
    Locale locale = const Locale('en'),
  }) async {
    final localizations = lookupAppLocalizations(locale);
    final document = pw.Document();
    final pageTheme = await _pageTheme(locale);
    document.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        build: (context) => [
          pw.Text(
            localizations.monthlyFeesReport,
            style: pw.Theme.of(context).defaultTextStyle
                .copyWith(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            localizations.reportMonth(_monthLabel(localizations, report.month)),
          ),
          pw.Text(localizations.reportTotalStudents('${report.totalStudents}')),
          pw.SizedBox(height: 12),
          _summaryTable([
            [localizations.paid, '${report.counts.paid}'],
            [localizations.unpaid, '${report.counts.unpaid}'],
          ]),
          pw.SizedBox(height: 16),
          pw.Text(localizations.paidAndUnpaidStudents),
          _feePie(report.counts, localizations),
          pw.SizedBox(height: 12),
          pw.Text(localizations.recent12MonthComparison),
          _feeMonthlyBars(
            ReportChartData.feeMonthComparison(
              report,
              formatMonth: (month) => _monthLabel(localizations, month),
            ),
            localizations,
          ),
          pw.SizedBox(height: 16),
          pw.Text(localizations.studentWiseStatus),
          pw.SizedBox(height: 6),
          _feeStatusesTable(report.studentStatuses, localizations),
        ],
      ),
    );
    return document.save();
  }

  Future<Uri?> saveAttendancePdf(
    IndividualAttendanceReport report, {
    Locale locale = const Locale('en'),
  }) async {
    final bytes = await buildAttendancePdf(report, locale: locale);
    final localizations = lookupAppLocalizations(locale);
    return _saveHandler(
      fileName: _attendanceFileName(report),
      bytes: bytes,
      dialogTitle: localizations.savePdfReport,
    );
  }

  Future<ShareResult> shareAttendancePdf(
    IndividualAttendanceReport report, {
    Locale locale = const Locale('en'),
  }) async {
    final bytes = await buildAttendancePdf(report, locale: locale);
    return _shareHandler(fileName: _attendanceFileName(report), bytes: bytes);
  }

  Future<Uri?> saveFeesPdf(
    MonthlyFeesReport report, {
    Locale locale = const Locale('en'),
  }) async {
    final bytes = await buildFeesPdf(report, locale: locale);
    final localizations = lookupAppLocalizations(locale);
    return _saveHandler(
      fileName: 'fees_${_monthKey(report.month)}.pdf',
      bytes: bytes,
      dialogTitle: localizations.savePdfReport,
    );
  }

  Future<ShareResult> shareFeesPdf(
    MonthlyFeesReport report, {
    Locale locale = const Locale('en'),
  }) async {
    final bytes = await buildFeesPdf(report, locale: locale);
    return _shareHandler(
      fileName: 'fees_${_monthKey(report.month)}.pdf',
      bytes: bytes,
    );
  }
}

Future<pw.PageTheme> _pageTheme(Locale locale) async {
  if (locale.languageCode != 'ur') {
    return const pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      textDirection: pw.TextDirection.ltr,
    );
  }

  final fontData = await rootBundle.load('assets/fonts/NotoNaskhArabic.ttf');
  final font = pw.Font.ttf(fontData);
  return pw.PageTheme(
    pageFormat: PdfPageFormat.a4,
    textDirection: pw.TextDirection.rtl,
    theme: pw.ThemeData.withFont(
      base: font,
      bold: font,
      italic: font,
      boldItalic: font,
    ),
  );
}

Future<Uri?> _saveWithPicker({
  required String fileName,
  required Uint8List bytes,
  required String dialogTitle,
}) {
  return FilePicker.saveFile(
    fileName: fileName,
    bytes: bytes,
    mimeType: 'application/pdf',
    dialogTitle: dialogTitle,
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

pw.Widget _attendancePie(
  AttendanceCountSummary counts,
  AppLocalizations localizations,
) {
  final slices = ReportChartData.attendanceDistribution(counts);
  if (counts.markedTotal == 0) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 24),
      child: pw.Text(localizations.noAttendanceDataThisMonth),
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
              legend: _categoryName(localizations, slice.category),
              color: _pdfColor(slice.category),
              innerRadius: 28,
              legendPosition: pw.PieLegendPosition.auto,
            ),
      ],
    ),
  );
}

pw.Widget _attendanceDailyBars(
  List<ReportBarEntry> entries,
  AppLocalizations localizations,
) {
  if (!entries.any((entry) => entry.hasData)) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 24),
      child: pw.Text(localizations.noMarkedAttendanceDays),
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
          localizations.present,
          PdfColors.teal,
          -3,
        ),
        _attendanceBars(
          entries,
          ReportChartCategory.absent,
          localizations.absent,
          PdfColors.red,
          0,
        ),
        _attendanceBars(
          entries,
          ReportChartCategory.leave,
          localizations.leave,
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

pw.Widget _attendanceTrend(
  List<ReportLineEntry> points,
  AppLocalizations localizations,
) {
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
      child: pw.Text(localizations.noAttendancePercentageHistory),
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
            legend: index == 0 ? localizations.attendancePercent : null,
            drawPoints: true,
          ),
      ],
    ),
  );
}

pw.Widget _feePie(FeeCountSummary counts, AppLocalizations localizations) {
  if (counts.total == 0) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 24),
      child: pw.Text(localizations.noStudentsToReport),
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
            legend: localizations.paid,
            color: PdfColors.teal,
            innerRadius: 28,
          ),
        if (counts.unpaid > 0)
          pw.PieDataSet(
            value: counts.unpaid,
            legend: localizations.unpaid,
            color: PdfColors.red,
            innerRadius: 28,
          ),
      ],
    ),
  );
}

pw.Widget _feeMonthlyBars(
  List<ReportBarEntry> points,
  AppLocalizations localizations,
) {
  if (!points.any((point) => point.hasData)) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 24),
      child: pw.Text(localizations.noStudentsToCompare),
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
          legend: localizations.paid,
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
          legend: localizations.unpaid,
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

pw.Widget _attendanceHistoryTable(
  List<DailyAttendanceEntry> entries,
  AppLocalizations localizations,
) {
  return pw.Table(
    border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
    columnWidths: {
      0: const pw.FlexColumnWidth(2),
      1: const pw.FlexColumnWidth(1),
    },
    children: [
      _tableHeader([localizations.date, localizations.status]),
      for (final entry in entries)
        pw.TableRow(
          children: [
            _tableCell(_dateLabel(entry.date)),
            _tableCell(
              entry.status == null
                  ? localizations.unmarked
                  : _attendanceStatus(localizations, entry.status!),
            ),
          ],
        ),
    ],
  );
}

pw.Widget _feeStatusesTable(
  List<StudentFeeStatus> statuses,
  AppLocalizations localizations,
) {
  return pw.Table(
    border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
    columnWidths: {
      0: const pw.FlexColumnWidth(2),
      1: const pw.FlexColumnWidth(1),
    },
    children: [
      _tableHeader([localizations.studentSelector, localizations.status]),
      for (final status in statuses)
        pw.TableRow(
          children: [
            _tableCell(status.student.name),
            _tableCell(
              status.status == FeeStatus.paid
                  ? localizations.paid
                  : localizations.unpaid,
            ),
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

String _categoryName(
  AppLocalizations localizations,
  ReportChartCategory category,
) => switch (category) {
  ReportChartCategory.present => localizations.present,
  ReportChartCategory.absent => localizations.absent,
  ReportChartCategory.leave => localizations.leave,
  ReportChartCategory.paid => localizations.paid,
  ReportChartCategory.unpaid => localizations.unpaid,
  ReportChartCategory.attendancePercentage => localizations.attendanceLabel,
};

String _attendanceStatus(
  AppLocalizations localizations,
  AttendanceStatus status,
) => switch (status) {
  AttendanceStatus.present => localizations.present,
  AttendanceStatus.absent => localizations.absent,
  AttendanceStatus.leave => localizations.leave,
};

String _monthLabel(AppLocalizations localizations, DateTime month) {
  final monthName = switch (month.month) {
    1 => localizations.monthJan,
    2 => localizations.monthFeb,
    3 => localizations.monthMar,
    4 => localizations.monthApr,
    5 => localizations.monthMay,
    6 => localizations.monthJun,
    7 => localizations.monthJul,
    8 => localizations.monthAug,
    9 => localizations.monthSep,
    10 => localizations.monthOct,
    11 => localizations.monthNov,
    12 => localizations.monthDec,
    _ => throw ArgumentError.value(month.month, 'month'),
  };
  return '$monthName ${month.year}';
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
