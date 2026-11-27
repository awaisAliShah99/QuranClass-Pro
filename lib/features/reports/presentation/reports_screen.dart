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
                  'Reports',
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
                        label: Text(_sectionLabel(section)),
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
                    message: controller.errorMessage!,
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
                      controller,
                      report,
                    ),
                    ReportsSection.overall => _buildOverall(
                      controller,
                      controller.overallReport,
                    ),
                    ReportsSection.fees => _buildFees(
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
    ReportsController controller,
    IndividualAttendanceReport? report,
  ) {
    if (controller.students.isEmpty || report == null) {
      return const _EmptyPanel(
        title: 'No students yet',
        message: 'Add students to view individual attendance reports.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          key: const ValueKey('reportStudentSelector'),
          initialValue: controller.selectedStudentId,
          decoration: const InputDecoration(
            labelText: 'Student',
            border: OutlineInputBorder(),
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
          title: 'Attendance distribution',
          slices: ReportChartData.attendanceDistribution(report.counts),
        ),
        const SizedBox(height: 12),
        ReportBarChart(
          title: 'Daily attendance counts',
          entries: ReportChartData.individualDailyAttendance(report),
          categories: const [
            ReportChartCategory.present,
            ReportChartCategory.absent,
            ReportChartCategory.leave,
          ],
        ),
        const SizedBox(height: 12),
        ReportLineChart(
          title: 'Attendance percentage · last 12 months',
          entries: ReportChartData.individualAttendanceTrend(report),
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
    ReportsController controller,
    OverallAttendanceReport? report,
  ) {
    if (report == null) {
      return const _EmptyPanel(
        title: 'No class data',
        message: 'Class attendance reports are not available.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        _StatisticCards(
          values: [
            ('Total students', '${report.totalStudents}'),
            ('Present', '${report.counts.present}'),
            ('Absent', '${report.counts.absent}'),
            ('Leave', '${report.counts.leave}'),
          ],
        ),
        const SizedBox(height: 12),
        ReportDoughnutChart(
          title: 'Class attendance distribution',
          slices: ReportChartData.attendanceDistribution(report.counts),
        ),
        const SizedBox(height: 12),
        ReportBarChart(
          title: 'Student attendance percentages',
          entries: ReportChartData.classStudentPercentages(report),
          categories: const [ReportChartCategory.attendancePercentage],
        ),
        const SizedBox(height: 12),
        ReportLineChart(
          title: 'Class attendance trend · last 12 months',
          entries: ReportChartData.classAttendanceTrend(report),
        ),
        const SizedBox(height: 12),
        _LowAttendanceCard(
          students: report.lowAttendanceStudents,
          threshold: OverallAttendanceReport.lowAttendanceThreshold,
        ),
        if (controller.students.isEmpty)
          const _EmptyPanel(
            title: 'No students yet',
            message: 'Add students to start tracking class attendance.',
          ),
      ],
    );
  }

  Widget _buildFees(ReportsController controller, MonthlyFeesReport? report) {
    if (report == null || controller.students.isEmpty) {
      return const _EmptyPanel(
        title: 'No students yet',
        message: 'Add students to view monthly fees reports.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        _StatisticCards(
          values: [
            ('Total students', '${report.totalStudents}'),
            ('Paid', '${report.counts.paid}'),
            ('Unpaid', '${report.counts.unpaid}'),
          ],
        ),
        const SizedBox(height: 12),
        ReportDoughnutChart(
          title: 'Monthly fee status',
          slices: ReportChartData.feeDistribution(report.counts),
        ),
        const SizedBox(height: 12),
        ReportBarChart(
          title: 'Paid and Unpaid · recent 12 months',
          entries: ReportChartData.feeMonthComparison(report),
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
    await _runSave(() => _pdfService.saveAttendancePdf(report));
  }

  Future<void> _shareAttendance(IndividualAttendanceReport report) async {
    await _runShare(() => _pdfService.shareAttendancePdf(report));
  }

  Future<void> _saveFees(MonthlyFeesReport report) async {
    await _runSave(() => _pdfService.saveFeesPdf(report));
  }

  Future<void> _shareFees(MonthlyFeesReport report) async {
    await _runShare(() => _pdfService.shareFeesPdf(report));
  }

  Future<void> _runSave(Future<Uri?> Function() save) async {
    setState(() => _isExporting = true);
    try {
      final result = await save();
      if (!mounted) {
        return;
      }
      if (result == null) {
        _showMessage('Export canceled.');
      } else {
        _showMessage('PDF saved.');
      }
    } catch (_) {
      if (mounted) {
        _showMessage('Could not export the report.');
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _runShare(Future<ShareResult> Function() share) async {
    setState(() => _isExporting = true);
    try {
      final result = await share();
      if (!mounted) {
        return;
      }
      switch (result.status) {
        case ShareResultStatus.success:
          _showMessage('Share action selected.');
        case ShareResultStatus.dismissed:
          _showMessage('Sharing canceled.');
        case ShareResultStatus.unavailable:
          _showMessage('Share sheet opened; result is unavailable.');
      }
    } catch (_) {
      if (mounted) {
        _showMessage('Could not share the report.');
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
          tooltip: 'Previous month',
          onPressed: canPrevious
              ? () => controller.selectMonth(
                  DateTime(selected.year, selected.month - 1),
                )
              : null,
          icon: const Icon(Icons.chevron_left),
        );
        final nextButton = IconButton(
          key: const ValueKey('reportsNextMonthButton'),
          tooltip: 'Next month',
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
              monthButton,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  previousButton,
                  const Text('Change month'),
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
    return _StatisticCards(
      values: [
        ('Present', '${counts.present}'),
        ('Absent', '${counts.absent}'),
        ('Leave', '${counts.leave}'),
        (
          'Attendance',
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
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (label, value) in values)
          SizedBox(
            width: 158,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(value, style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AttendanceHistoryCard extends StatelessWidget {
  const _AttendanceHistoryCard({required this.entries});

  final List<DailyAttendanceEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Daily attendance history',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            if (entries.isEmpty)
              const Text('No marked attendance records for this month.')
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
                        ? 'Unmarked'
                        : _attendanceStatusLabel(entry.status!),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Low attendance · below ${threshold.toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (students.isEmpty)
              const Text('No students with low attendance this month.')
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Student fee status',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final status in report.studentStatuses)
              ListTile(
                key: ValueKey('reportFeeStatus_${status.student.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text(status.student.name),
                subtitle: Text(
                  status.hasSavedRecord
                      ? (status.status == FeeStatus.paid ? 'Paid' : 'Unpaid')
                      : 'Unpaid · no record saved',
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
                  tooltip: 'Fee history for ${status.student.name}',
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
    return AlertDialog(
      title: Text('${widget.studentName} fee history'),
      content: SizedBox(
        width: 360,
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
              return const Text('Could not load fee history.');
            }
            final records = snapshot.data!;
            if (records.isEmpty) {
              return const Text('No fee history yet.');
            }
            return SizedBox(
              height: 280,
              child: ListView(
                children: [
                  for (final record in records)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        MaterialLocalizations.of(context)
                            .formatMonthYear(record.month),
                      ),
                      trailing: Text(
                        record.status == FeeStatus.paid ? 'Paid' : 'Unpaid',
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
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
          label: const Text('Save PDF'),
        ),
        OutlinedButton.icon(
          key: const ValueKey('reportSharePdfButton'),
          onPressed: isExporting ? null : onShare,
          icon: const Icon(Icons.share_outlined),
          label: const Text('Share PDF'),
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
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(child: Text(message)),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

String _attendanceStatusLabel(AttendanceStatus status) => switch (status) {
  AttendanceStatus.present => 'Present',
  AttendanceStatus.absent => 'Absent',
  AttendanceStatus.leave => 'Leave',
};

String _sectionLabel(ReportsSection section) => switch (section) {
  ReportsSection.individual => 'Student',
  ReportsSection.overall => 'Class',
  ReportsSection.fees => 'Fees',
};
