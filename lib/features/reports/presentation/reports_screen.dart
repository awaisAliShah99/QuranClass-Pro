import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';
import 'package:hifaz_tracker/features/reports/domain/report_models.dart';
import 'package:hifaz_tracker/features/reports/presentation/state/reports_controller.dart';
import 'package:hifaz_tracker/features/reports/presentation/widgets/report_charts.dart';
import 'package:hifaz_tracker/features/reports/services/report_pdf_service.dart';
import 'package:hifaz_tracker/l10n/app_localizations.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final ReportPdfService _pdfService = ReportPdfService();
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(context.read<ReportsController>().refresh());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ReportsController>();
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context)!;
    final report = controller.individualReport;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  localizations.reports,
                  key: const ValueKey('reportsScreenTitle'),
                  style: theme.textTheme.headlineSmall?.copyWith(fontSize: 28),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    for (final section in ReportsSection.values)
                      ChoiceChip(
                        label: Text(_sectionLabel(localizations, section)),
                        selected: controller.selectedSection == section,
                        onSelected: (_) => controller.selectSection(section),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _MonthSelector(controller: controller),
                if (controller.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  _ErrorPanel(
                    message: _reportErrorMessage(
                      localizations,
                      controller.errorMessage!,
                    ),
                    onRetry: () => unawaited(controller.refresh()),
                  ),
                ],
                if (controller.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(36),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  switch (controller.selectedSection) {
                    ReportsSection.individual => _buildIndividual(
                      context,
                      controller,
                      report,
                    ),
                    ReportsSection.overall => _buildOverall(
                      context,
                      controller,
                      controller.overallReport,
                    ),
                    ReportsSection.fees => _buildFees(
                      context,
                      controller,
                      controller.feesReport,
                    ),
                  },
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIndividual(
    BuildContext context,
    ReportsController controller,
    IndividualAttendanceReport? report,
  ) {
    final localizations = AppLocalizations.of(context)!;
    if (controller.students.isEmpty || report == null) {
      return _EmptyPanel(
        title: localizations.noStudentsYet,
        message: localizations.addStudentsForIndividualReports,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          key: const ValueKey('reportStudentSelector'),
          initialValue: controller.selectedStudentId,
          decoration: InputDecoration(
            labelText: localizations.studentSelector,
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final student in controller.students)
              DropdownMenuItem(value: student.id, child: Text(student.name)),
          ],
          onChanged: (studentId) {
            controller.selectStudent(studentId);
          },
        ),
        const SizedBox(height: 14),
        _AttendanceSummaryCards(counts: report.counts),
        const SizedBox(height: 12),
        ReportDoughnutChart(
          title: localizations.attendanceDistribution,
          slices: ReportChartData.attendanceDistribution(report.counts),
        ),
        const SizedBox(height: 12),
        ReportBarChart(
          title: localizations.dailyAttendanceCounts,
          entries: ReportChartData.individualDailyAttendance(report),
          categories: const [
            ReportChartCategory.present,
            ReportChartCategory.absent,
            ReportChartCategory.leave,
          ],
        ),
        const SizedBox(height: 12),
        ReportLineChart(
          title: localizations.attendancePercentageLast12Months,
          entries: ReportChartData.individualAttendanceTrend(
            report,
            formatMonth: (month) => _localizedMonthLabel(localizations, month),
          ),
        ),
        const SizedBox(height: 12),
        _AttendanceHistoryCard(entries: report.dailyHistory),
        const SizedBox(height: 12),
        _ExportButtons(
          isExporting: _isExporting,
          onSave: () => _saveAttendance(report),
          onShare: () => _shareAttendance(report),
        ),
      ],
    );
  }

  Widget _buildOverall(
    BuildContext context,
    ReportsController controller,
    OverallAttendanceReport? report,
  ) {
    final localizations = AppLocalizations.of(context)!;
    if (report == null) {
      return _EmptyPanel(
        title: localizations.noClassData,
        message: localizations.classAttendanceUnavailable,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        _StatisticCards(
          values: [
            (localizations.totalStudents, '${report.totalStudents}'),
            (localizations.present, '${report.counts.present}'),
            (localizations.absent, '${report.counts.absent}'),
            (localizations.leave, '${report.counts.leave}'),
          ],
        ),
        const SizedBox(height: 12),
        ReportDoughnutChart(
          title: localizations.classAttendanceDistribution,
          slices: ReportChartData.attendanceDistribution(report.counts),
        ),
        const SizedBox(height: 12),
        ReportBarChart(
          title: localizations.studentAttendancePercentages,
          entries: ReportChartData.classStudentPercentages(report),
          categories: const [ReportChartCategory.attendancePercentage],
        ),
        const SizedBox(height: 12),
        ReportLineChart(
          title: localizations.classAttendanceTrendLast12Months,
          entries: ReportChartData.classAttendanceTrend(
            report,
            formatMonth: (month) => _localizedMonthLabel(localizations, month),
          ),
        ),
        const SizedBox(height: 12),
        _LowAttendanceCard(
          students: report.lowAttendanceStudents,
          threshold: OverallAttendanceReport.lowAttendanceThreshold,
        ),
        if (controller.students.isEmpty)
          _EmptyPanel(
            title: localizations.noStudentsYet,
            message: localizations.addStudentsForClassAttendance,
          ),
      ],
    );
  }

  Widget _buildFees(
    BuildContext context,
    ReportsController controller,
    MonthlyFeesReport? report,
  ) {
    final localizations = AppLocalizations.of(context)!;
    if (report == null || controller.students.isEmpty) {
      return _EmptyPanel(
        title: localizations.noStudentsYet,
        message: localizations.addStudentsForFeesReports,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        _StatisticCards(
          values: [
            (localizations.totalStudents, '${report.totalStudents}'),
            (localizations.paid, '${report.counts.paid}'),
            (localizations.unpaid, '${report.counts.unpaid}'),
          ],
        ),
        const SizedBox(height: 12),
        ReportDoughnutChart(
          title: localizations.monthlyFeeStatus,
          slices: ReportChartData.feeDistribution(report.counts),
        ),
        const SizedBox(height: 12),
        ReportBarChart(
          title: localizations.paidUnpaidRecent12Months,
          entries: ReportChartData.feeMonthComparison(
            report,
            formatMonth: (month) => _localizedMonthLabel(localizations, month),
          ),
          responsiveMonthLabels: true,
          categories: const [
            ReportChartCategory.paid,
            ReportChartCategory.unpaid,
          ],
        ),
        const SizedBox(height: 12),
        _FeeStatusesCard(
          report: report,
          onHistory: (studentId, studentName) =>
              _showFeeHistory(controller, studentId, studentName),
        ),
        const SizedBox(height: 12),
        _ExportButtons(
          isExporting: _isExporting,
          onSave: () => _saveFees(report),
          onShare: () => _shareFees(report),
        ),
      ],
    );
  }

  Future<void> _saveAttendance(IndividualAttendanceReport report) async {
    await _runSave(
      () => _pdfService.saveAttendancePdf(
        report,
        locale: Localizations.localeOf(context),
      ),
    );
  }

  Future<void> _shareAttendance(IndividualAttendanceReport report) async {
    await _runShare(
      () => _pdfService.shareAttendancePdf(
        report,
        locale: Localizations.localeOf(context),
      ),
    );
  }

  Future<void> _saveFees(MonthlyFeesReport report) async {
    await _runSave(
      () => _pdfService.saveFeesPdf(
        report,
        locale: Localizations.localeOf(context),
      ),
    );
  }

  Future<void> _shareFees(MonthlyFeesReport report) async {
    await _runShare(
      () => _pdfService.shareFeesPdf(
        report,
        locale: Localizations.localeOf(context),
      ),
    );
  }

  Future<void> _runSave(Future<Uri?> Function() save) async {
    final localizations = AppLocalizations.of(context)!;
    setState(() => _isExporting = true);
    try {
      final result = await save();
      if (!mounted) {
        return;
      }
      if (result == null) {
        _showMessage(localizations.exportCanceled);
      } else {
        _showMessage(localizations.pdfSaved);
      }
    } catch (_) {
      if (mounted) {
        _showMessage(localizations.couldNotExportReport);
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _runShare(Future<ShareResult> Function() share) async {
    final localizations = AppLocalizations.of(context)!;
    setState(() => _isExporting = true);
    try {
      final result = await share();
      if (!mounted) {
        return;
      }
      switch (result.status) {
        case ShareResultStatus.success:
          _showMessage(localizations.shareActionSelected);
        case ShareResultStatus.dismissed:
          _showMessage(localizations.sharingCanceled);
        case ShareResultStatus.unavailable:
          _showMessage(localizations.shareResultUnavailable);
      }
    } catch (_) {
      if (mounted) {
        _showMessage(localizations.couldNotShareReport);
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showFeeHistory(
    ReportsController controller,
    int studentId,
    String studentName,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) => _FeeHistoryDialog(
        studentName: studentName,
        loadHistory: () => controller.getFeeHistory(studentId),
      ),
    );
  }
}

class _MonthSelector extends StatelessWidget {
  const _MonthSelector({required this.controller});

  final ReportsController controller;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final selected = controller.selectedMonth;
    final canPrevious = selected.isAfter(controller.firstAvailableMonth);
    final canNext = selected.isBefore(controller.currentMonth);
    return LayoutBuilder(
      builder: (context, constraints) {
        final monthButton = OutlinedButton.icon(
          key: const ValueKey('reportsMonthButton'),
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: selected,
              firstDate: controller.firstAvailableMonth,
              lastDate: controller.currentMonth,
              initialEntryMode: DatePickerEntryMode.calendarOnly,
            );
            if (picked != null) {
              controller.selectMonth(picked);
            }
          },
          icon: const Icon(Icons.calendar_month_outlined),
          label: Text(
            MaterialLocalizations.of(context).formatMonthYear(selected),
          ),
        );
        final previousButton = IconButton(
          key: const ValueKey('reportsPreviousMonthButton'),
          tooltip: localizations.previousMonth,
          onPressed: canPrevious
              ? () => controller.selectMonth(
                  DateTime(selected.year, selected.month - 1),
                )
              : null,
          icon: const Icon(Icons.chevron_left),
        );
        final nextButton = IconButton(
          key: const ValueKey('reportsNextMonthButton'),
          tooltip: localizations.nextMonth,
          onPressed: canNext
              ? () => controller.selectMonth(
                  DateTime(selected.year, selected.month + 1),
                )
              : null,
          icon: const Icon(Icons.chevron_right),
        );
        if (constraints.maxWidth < 360) {
          return Column(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                child: monthButton,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  previousButton,
                  Flexible(
                    child: Text(
                      localizations.changeMonth,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  nextButton,
                ],
              ),
            ],
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [previousButton, monthButton, nextButton],
        );
      },
    );
  }
}

class _AttendanceSummaryCards extends StatelessWidget {
  const _AttendanceSummaryCards({required this.counts});

  final AttendanceCountSummary counts;

  @override
  Widget build(BuildContext context) {
    final percentage = counts.attendancePercentage;
    final localizations = AppLocalizations.of(context)!;
    return _StatisticCards(
      values: [
        (localizations.present, '${counts.present}'),
        (localizations.absent, '${counts.absent}'),
        (localizations.leave, '${counts.leave}'),
        (
          localizations.attendanceSummary,
          percentage == null ? '—' : '${percentage.toStringAsFixed(1)}%',
        ),
      ],
    );
  }
}

class _StatisticCards extends StatelessWidget {
  const _StatisticCards({required this.values});

  final List<(String, String)> values;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth < 164
            ? constraints.maxWidth
            : (constraints.maxWidth - 8) / 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (label, value) in values)
              SizedBox(
                width: cardWidth,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          value,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AttendanceHistoryCard extends StatelessWidget {
  const _AttendanceHistoryCard({required this.entries});

  final List<DailyAttendanceEntry> entries;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              localizations.dailyAttendanceHistory,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            if (entries.isEmpty)
              Text(localizations.noMarkedAttendanceThisMonth)
            else
              for (final entry in entries)
                ListTile(
                  key: ValueKey('reportAttendance_${entry.date.day}'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    MaterialLocalizations.of(context)
                        .formatMediumDate(entry.date),
                  ),
                  trailing: Text(
                    entry.status == null
                        ? localizations.unmarked
                        : _attendanceStatusLabel(localizations, entry.status!),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _LowAttendanceCard extends StatelessWidget {
  const _LowAttendanceCard({required this.students, required this.threshold});

  final List<StudentAttendanceMetric> students;
  final double threshold;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              localizations.lowAttendanceBelow(threshold.toStringAsFixed(0)),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (students.isEmpty)
              Text(localizations.noStudentsLowAttendance)
            else
              for (final metric in students)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(metric.student.name),
                  trailing: Text(
                    '${metric.attendancePercentage!.toStringAsFixed(1)}%',
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _FeeStatusesCard extends StatelessWidget {
  const _FeeStatusesCard({required this.report, required this.onHistory});

  final MonthlyFeesReport report;
  final void Function(int studentId, String name) onHistory;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              localizations.studentFeeStatus,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final status in report.studentStatuses)
              ListTile(
                key: ValueKey('reportFeeStatus_${status.student.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text(status.student.name),
                subtitle: Text(
                  status.hasSavedRecord
                      ? (status.status == FeeStatus.paid
                            ? localizations.paid
                            : localizations.unpaid)
                      : localizations.unpaidNoRecord,
                ),
                leading: Icon(
                  status.status == FeeStatus.paid
                      ? Icons.check_circle
                      : Icons.cancel,
                  color: status.status == FeeStatus.paid
                      ? Colors.green
                      : Theme.of(context).colorScheme.error,
                ),
                trailing: IconButton(
                  tooltip: localizations.feeHistoryFor(status.student.name),
                  onPressed: () =>
                      onHistory(status.student.id, status.student.name),
                  icon: const Icon(Icons.history),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FeeHistoryDialog extends StatefulWidget {
  const _FeeHistoryDialog({
    required this.studentName,
    required this.loadHistory,
  });

  final String studentName;
  final Future<List<FeeRecord>> Function() loadHistory;

  @override
  State<_FeeHistoryDialog> createState() => _FeeHistoryDialogState();
}

class _FeeHistoryDialogState extends State<_FeeHistoryDialog> {
  late final Future<List<FeeRecord>> _history = widget.loadHistory();

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(localizations.studentFeeHistory(widget.studentName)),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: FutureBuilder<List<FeeRecord>>(
          future: _history,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 70,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Text(localizations.couldNotLoadFeeHistory);
            }
            final records = snapshot.data!;
            if (records.isEmpty) {
              return Text(localizations.noFeeHistoryYet);
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final record in records)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      MaterialLocalizations.of(context)
                          .formatMonthYear(record.month),
                    ),
                    trailing: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 112),
                      child: Text(
                        record.status == FeeStatus.paid
                            ? localizations.paid
                            : localizations.unpaid,
                        textAlign: TextAlign.end,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(localizations.close),
        ),
      ],
    );
  }
}

class _ExportButtons extends StatelessWidget {
  const _ExportButtons({
    required this.isExporting,
    required this.onSave,
    required this.onShare,
  });

  final bool isExporting;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          key: const ValueKey('reportSavePdfButton'),
          onPressed: isExporting ? null : onSave,
          icon: isExporting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_alt_outlined),
          label: Text(AppLocalizations.of(context)!.savePdf),
        ),
        OutlinedButton.icon(
          key: const ValueKey('reportSharePdfButton'),
          onPressed: isExporting ? null : onShare,
          icon: const Icon(Icons.share_outlined),
          label: Text(AppLocalizations.of(context)!.sharePdf),
        ),
      ],
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          children: [
            Icon(
              Icons.insert_chart_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 10),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(child: Text(message)),
            TextButton(onPressed: onRetry, child: Text(localizations.retry)),
          ],
        ),
      ),
    );
  }
}

String _attendanceStatusLabel(
  AppLocalizations localizations,
  AttendanceStatus status,
) => switch (status) {
  AttendanceStatus.present => localizations.present,
  AttendanceStatus.absent => localizations.absent,
  AttendanceStatus.leave => localizations.leave,
};

String _sectionLabel(AppLocalizations localizations, ReportsSection section) =>
    switch (section) {
      ReportsSection.individual => localizations.studentSection,
      ReportsSection.overall => localizations.classSection,
      ReportsSection.fees => localizations.feesSection,
    };

String _reportErrorMessage(AppLocalizations localizations, String message) =>
    switch (message) {
      'Could not load reports.' => localizations.couldNotLoadReports,
      _ => message,
    };

String _localizedMonthLabel(AppLocalizations localizations, DateTime month) {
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
  return '$monthName ${month.year % 100}';
}
