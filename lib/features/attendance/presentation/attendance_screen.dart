import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/attendance/presentation/state/attendance_controller.dart';
import 'package:hifaz_tracker/features/students/domain/student.dart';
import 'package:hifaz_tracker/features/students/presentation/state/student_controller.dart';
import 'package:hifaz_tracker/l10n/app_localizations.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final controller = context.read<AttendanceController>();
        unawaited(controller.selectDate(controller.selectedDate));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final attendanceController = context.watch<AttendanceController>();
    final studentController = context.watch<StudentController>();
    final localizations = AppLocalizations.of(context)!;
    final today = dateOnly(DateTime.now());
    final selectedDate = attendanceController.selectedDate;
    final dateLabel = MaterialLocalizations.of(context)
        .formatMediumDate(selectedDate);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              localizations.attendance,
              key: const ValueKey('attendanceScreenTitle'),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  key: const ValueKey('attendancePreviousDateButton'),
                  tooltip: localizations.previousDay,
                  onPressed: () => _changeDate(
                    attendanceController,
                    selectedDate.subtract(const Duration(days: 1)),
                  ),
                  icon: const Icon(Icons.chevron_left),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('attendanceDateButton'),
                  onPressed: () => _pickDate(attendanceController),
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(dateLabel),
                ),
                IconButton(
                  key: const ValueKey('attendanceNextDateButton'),
                  tooltip: localizations.nextDay,
                  onPressed: selectedDate.isBefore(today)
                      ? () => _changeDate(
                          attendanceController,
                          selectedDate.add(const Duration(days: 1)),
                        )
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (attendanceController.errorMessage != null) ...[
              Text(
                _attendanceErrorMessage(
                  localizations,
                  attendanceController.errorMessage!,
                ),
                key: const ValueKey('attendanceErrorMessage'),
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
                  localizations.addStudentsToRecordAttendance,
                  textAlign: TextAlign.center,
                ),
              )
            else if (attendanceController.isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              for (final student in studentController.students)
                _StudentAttendanceCard(
                  student: student,
                  selectedStatus: attendanceController.statuses[student.id],
                  isSaving: attendanceController.isSaving(student.id),
                  onStatusSelected: (status) {
                    unawaited(
                      attendanceController.saveStatus(student.id, status),
                    );
                  },
                  onShowHistory: () => _showStudentHistory(
                    context,
                    attendanceController,
                    student,
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate(AttendanceController controller) async {
    final today = dateOnly(DateTime.now());
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: controller.selectedDate,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (pickedDate != null && mounted) {
      await controller.selectDate(pickedDate);
    }
  }

  Future<void> _changeDate(
    AttendanceController controller,
    DateTime date,
  ) async {
    await controller.selectDate(date);
  }

  Future<void> _showStudentHistory(
    BuildContext context,
    AttendanceController controller,
    Student student,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) => _AttendanceHistoryDialog(
        student: student,
        loadHistory: () => controller.getStudentHistory(student.id),
      ),
    );
  }
}

class _StudentAttendanceCard extends StatelessWidget {
  const _StudentAttendanceCard({
    required this.student,
    required this.selectedStatus,
    required this.isSaving,
    required this.onStatusSelected,
    required this.onShowHistory,
  });

  final Student student;
  final AttendanceStatus? selectedStatus;
  final bool isSaving;
  final ValueChanged<AttendanceStatus> onStatusSelected;
  final VoidCallback onShowHistory;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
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
                  child: Text(
                    student.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: localizations.attendanceHistoryFor(student.name),
                  onPressed: onShowHistory,
                  icon: const Icon(Icons.history),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final status in AttendanceStatus.values)
                  ChoiceChip(
                    label: Text(_statusLabel(localizations, status)),
                    selected: selectedStatus == status,
                    onSelected: isSaving
                        ? null
                        : (selected) {
                            if (selected) {
                              onStatusSelected(status);
                            }
                          },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(
    AppLocalizations localizations,
    AttendanceStatus status,
  ) => switch (status) {
    AttendanceStatus.present => localizations.present,
    AttendanceStatus.absent => localizations.absent,
    AttendanceStatus.leave => localizations.leave,
  };
}

class _AttendanceHistoryDialog extends StatefulWidget {
  const _AttendanceHistoryDialog({
    required this.student,
    required this.loadHistory,
  });

  final Student student;
  final Future<List<Attendance>> Function() loadHistory;

  @override
  State<_AttendanceHistoryDialog> createState() =>
      _AttendanceHistoryDialogState();
}

class _AttendanceHistoryDialogState extends State<_AttendanceHistoryDialog> {
  late final Future<List<Attendance>> _history = widget.loadHistory();

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(localizations.studentAttendanceHistory(widget.student.name)),
      content: SizedBox(
        width: 360,
        child: FutureBuilder<List<Attendance>>(
          future: _history,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 72,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Text(localizations.couldNotLoadAttendanceHistory);
            }
            final records = snapshot.data!;
            if (records.isEmpty) {
              return Text(localizations.noAttendanceHistoryYet);
            }
            return SizedBox(
              height: 280,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: records.length,
                itemBuilder: (context, index) {
                  final record = records[index];
                  final dateLabel = MaterialLocalizations.of(context)
                      .formatMediumDate(record.date);
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(dateLabel),
                    trailing: Text(
                      _historyStatusLabel(localizations, record.status),
                    ),
                  );
                },
              ),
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

  String _historyStatusLabel(
    AppLocalizations localizations,
    AttendanceStatus status,
  ) => switch (status) {
    AttendanceStatus.present => localizations.present,
    AttendanceStatus.absent => localizations.absent,
    AttendanceStatus.leave => localizations.leave,
  };
}

String _attendanceErrorMessage(
  AppLocalizations localizations,
  String message,
) => switch (message) {
  'Could not load attendance.' => localizations.couldNotLoadAttendance,
  'Could not save attendance.' => localizations.couldNotSaveAttendance,
  _ => message,
};
