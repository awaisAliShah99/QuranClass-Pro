import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';
import 'package:hifaz_tracker/features/fees/presentation/state/fee_controller.dart';
import 'package:hifaz_tracker/features/students/domain/student.dart';
import 'package:hifaz_tracker/features/students/presentation/state/student_controller.dart';
import 'package:hifaz_tracker/l10n/app_localizations.dart';

class FeesScreen extends StatefulWidget {
  const FeesScreen({super.key});

  @override
  State<FeesScreen> createState() => _FeesScreenState();
}

class _FeesScreenState extends State<FeesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final controller = context.read<FeeController>();
        unawaited(controller.selectMonth(controller.selectedMonth));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final feeController = context.watch<FeeController>();
    final studentController = context.watch<StudentController>();
    final localizations = AppLocalizations.of(context)!;
    final selectedMonth = feeController.selectedMonth;
    final currentMonth = monthOnly(DateTime.now());
    final monthLabel = MaterialLocalizations.of(context)
        .formatMonthYear(selectedMonth);
    final canGoNext =
        selectedMonth.year < currentMonth.year ||
        (selectedMonth.year == currentMonth.year &&
            selectedMonth.month < currentMonth.month);
    final canGoPrevious =
        selectedMonth.year > 2000 ||
        (selectedMonth.year == 2000 && selectedMonth.month > 1);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              localizations.fees,
              key: const ValueKey('feesScreenTitle'),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final previousButton = IconButton(
                  key: const ValueKey('feesPreviousMonthButton'),
                  tooltip: localizations.previousMonth,
                  onPressed: canGoPrevious
                      ? () => _changeMonth(
                          feeController,
                          DateTime(selectedMonth.year, selectedMonth.month - 1),
                        )
                      : null,
                  icon: const Icon(Icons.chevron_left),
                );
                final monthButton = OutlinedButton.icon(
                  key: const ValueKey('feesMonthButton'),
                  onPressed: () => _pickMonth(feeController),
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(monthLabel, textAlign: TextAlign.center),
                );
                final nextButton = IconButton(
                  key: const ValueKey('feesNextMonthButton'),
                  tooltip: localizations.nextMonth,
                  onPressed: canGoNext
                      ? () => _changeMonth(
                          feeController,
                          DateTime(selectedMonth.year, selectedMonth.month + 1),
                        )
                      : null,
                  icon: const Icon(Icons.chevron_right),
                );

                if (constraints.maxWidth < 360) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth,
                        ),
                        child: monthButton,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          previousButton,
                          const SizedBox(width: 8),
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
            ),
            const SizedBox(height: 12),
            if (feeController.errorMessage != null) ...[
              Text(
                _feeErrorMessage(localizations, feeController.errorMessage!),
                key: const ValueKey('feesErrorMessage'),
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 12),
            ],
            if (studentController.isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (studentController.students.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  localizations.addStudentsToTrackFees,
                  textAlign: TextAlign.center,
                ),
              )
            else if (feeController.isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              for (final student in studentController.students)
                _StudentFeeCard(
                  student: student,
                  status:
                      feeController.statuses[student.id] ?? FeeStatus.unpaid,
                  isSaving: feeController.isSaving(student.id),
                  onStatusSelected: (status) {
                    unawaited(feeController.saveStatus(student.id, status));
                  },
                  onShowHistory: () =>
                      _showStudentHistory(context, feeController, student),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickMonth(FeeController controller) async {
    final currentMonth = monthOnly(DateTime.now());
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: controller.selectedMonth,
      firstDate: DateTime(2000),
      lastDate: currentMonth,
    );
    if (pickedDate != null && mounted) {
      await controller.selectMonth(pickedDate);
    }
  }

  Future<void> _changeMonth(FeeController controller, DateTime month) async {
    await controller.selectMonth(month);
  }

  Future<void> _showStudentHistory(
    BuildContext context,
    FeeController controller,
    Student student,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) => _FeeHistoryDialog(
        student: student,
        loadHistory: () => controller.getStudentHistory(student.id),
      ),
    );
  }
}

class _StudentFeeCard extends StatelessWidget {
  const _StudentFeeCard({
    required this.student,
    required this.status,
    required this.isSaving,
    required this.onStatusSelected,
    required this.onShowHistory,
  });

  final Student student;
  final FeeStatus status;
  final bool isSaving;
  final ValueChanged<FeeStatus> onStatusSelected;
  final VoidCallback onShowHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context)!;
    final isPaid = status == FeeStatus.paid;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(student.name, style: theme.textTheme.titleMedium),
                ),
                IconButton(
                  key: ValueKey('feeHistoryButton_${student.id}'),
                  tooltip: localizations.feeHistoryFor(student.name),
                  onPressed: onShowHistory,
                  icon: const Icon(Icons.history),
                ),
              ],
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final statusIndicator = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPaid ? Icons.check_circle : Icons.cancel,
                      key: ValueKey('feeStatusIcon_${student.id}'),
                      color: isPaid ? Colors.green : theme.colorScheme.error,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isPaid ? localizations.paid : localizations.unpaid,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                );
                final segmentedButton = SegmentedButton<FeeStatus>(
                  key: ValueKey('feeStatusControl_${student.id}'),
                  segments: [
                    ButtonSegment(
                      value: FeeStatus.paid,
                      label: Text(localizations.paid),
                    ),
                    ButtonSegment(
                      value: FeeStatus.unpaid,
                      label: Text(
                        localizations.unpaid,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                  selected: {status},
                  onSelectionChanged: isSaving
                      ? null
                      : (selection) {
                          onStatusSelected(selection.first);
                        },
                );

                if (constraints.maxWidth < 360) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      statusIndicator,
                      const SizedBox(height: 8),
                      segmentedButton,
                    ],
                  );
                }
                return Row(
                  children: [statusIndicator, const Spacer(), segmentedButton],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FeeHistoryDialog extends StatefulWidget {
  const _FeeHistoryDialog({required this.student, required this.loadHistory});

  final Student student;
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
      title: Text(localizations.studentFeeHistory(widget.student.name)),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: FutureBuilder<List<FeeRecord>>(
          future: _history,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 72,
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            record.status == FeeStatus.paid
                                ? Icons.check_circle
                                : Icons.cancel,
                            color: record.status == FeeStatus.paid
                                ? Colors.green
                                : Theme.of(context).colorScheme.error,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              record.status == FeeStatus.paid
                                  ? localizations.paid
                                  : localizations.unpaid,
                              textAlign: TextAlign.end,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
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

String _feeErrorMessage(AppLocalizations localizations, String message) =>
    switch (message) {
      'Could not load fee records.' => localizations.couldNotLoadFees,
      'Could not save fee status.' => localizations.couldNotSaveFeeStatus,
      _ => message,
    };
