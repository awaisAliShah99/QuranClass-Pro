import 'dart:async';

import 'package:flutter/material.dart';

import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/attendance/presentation/state/attendance_controller.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/state/hafiz_profile_controller.dart';
import 'package:hifaz_tracker/features/students/domain/student.dart';
import 'package:hifaz_tracker/features/students/presentation/state/student_controller.dart';
import 'package:hifaz_tracker/features/students/presentation/widgets/student_form_dialog.dart';
import 'package:hifaz_tracker/features/students/presentation/widgets/student_list_item.dart';
import 'package:hifaz_tracker/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AttendanceController? _attendanceController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = context.read<AttendanceController>();
    if (identical(controller, _attendanceController)) {
      return;
    }

    _attendanceController = controller;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          identical(context.read<AttendanceController>(), controller)) {
        unawaited(controller.ensureTodayLoaded());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<HafizProfileController>().name!;
    final studentController = context.watch<StudentController>();
    final attendanceController = context.watch<AttendanceController>();
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context)!;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 44,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    localizations.welcomeName(name),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    key: const ValueKey('homeAddStudentButton'),
                    onPressed: () =>
                        _showStudentDialog(context, studentController),
                    icon: const Icon(Icons.person_add_alt_1_outlined),
                    label: Text(localizations.addStudent),
                  ),
                  const SizedBox(height: 20),
                  _TodayAttendanceSummary(
                    attendanceController: attendanceController,
                    studentController: studentController,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    localizations.students,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    localizations.studentCount(
                      studentController.students.length,
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.72,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (studentController.isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (studentController.students.isEmpty)
                    _EmptyStudents(
                      onAdd: () =>
                          _showStudentDialog(context, studentController),
                    )
                  else
                    for (final student in studentController.students)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: StudentListItem(
                          student: student,
                          onEdit: () => _showStudentDialog(
                            context,
                            studentController,
                            student: student,
                          ),
                          onDelete: () => _confirmDelete(
                            context,
                            studentController,
                            student,
                          ),
                        ),
                      ),
                  if (studentController.errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _studentErrorMessage(
                        localizations,
                        studentController.errorMessage!,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showStudentDialog(
    BuildContext context,
    StudentController studentController, {
    Student? student,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StudentFormDialog(
          student: student,
          onSave: (name) => student == null
              ? studentController.addStudent(name)
              : studentController.updateStudent(student.id, name),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    StudentController studentController,
    Student student,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.deleteStudentTitle),
          content: Text(
            AppLocalizations.of(context)!.deleteStudentQuestion(student.name),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            FilledButton(
              key: const ValueKey('confirmStudentDeleteButton'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              child: Text(AppLocalizations.of(context)!.delete),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await studentController.deleteStudent(student.id);
    }
  }
}

class _TodayAttendanceSummary extends StatelessWidget {
  const _TodayAttendanceSummary({
    required this.attendanceController,
    required this.studentController,
  });

  final AttendanceController attendanceController;
  final StudentController studentController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context)!;
    final students = studentController.students;
    final statuses = attendanceController.todayStatuses;
    final studentLoadFailed =
        studentController.errorMessage == 'Could not load students.';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.today_outlined, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    localizations.todayAttendanceSummary,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (studentController.isLoading ||
                attendanceController.isTodayLoading)
              const SizedBox(
                height: 48,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (studentLoadFailed)
              _SummaryError(
                message: localizations.couldNotLoadStudents,
                retryLabel: localizations.retry,
                onRetry: studentController.load,
              )
            else if (attendanceController.todayErrorMessage != null)
              _SummaryError(
                message: localizations.couldNotLoadAttendance,
                retryLabel: localizations.retry,
                onRetry: () =>
                    unawaited(attendanceController.ensureTodayLoaded()),
              )
            else if (statuses == null)
              const SizedBox(
                height: 48,
                child: Center(child: CircularProgressIndicator()),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  const spacing = 8.0;
                  final columns = constraints.maxWidth >= 500 ? 4 : 2;
                  final itemWidth =
                      (constraints.maxWidth - spacing * (columns - 1)) /
                      columns;
                  final studentIds = {
                    for (final student in students) student.id,
                  };
                  int countFor(AttendanceStatus status) => statuses.entries
                      .where(
                        (entry) =>
                            studentIds.contains(entry.key) &&
                            entry.value == status,
                      )
                      .length;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      SizedBox(
                        width: itemWidth,
                        child: _SummaryMetric(
                          label: localizations.present,
                          count: countFor(AttendanceStatus.present),
                          color: theme.colorScheme.primary,
                          valueKey: const ValueKey(
                            'todayAttendancePresentCount',
                          ),
                        ),
                      ),
                      SizedBox(
                        width: itemWidth,
                        child: _SummaryMetric(
                          label: localizations.absent,
                          count: countFor(AttendanceStatus.absent),
                          color: theme.colorScheme.error,
                          valueKey: const ValueKey(
                            'todayAttendanceAbsentCount',
                          ),
                        ),
                      ),
                      SizedBox(
                        width: itemWidth,
                        child: _SummaryMetric(
                          label: localizations.leave,
                          count: countFor(AttendanceStatus.leave),
                          color: theme.colorScheme.tertiary,
                          valueKey: const ValueKey('todayAttendanceLeaveCount'),
                        ),
                      ),
                      SizedBox(
                        width: itemWidth,
                        child: _SummaryMetric(
                          label: localizations.totalStudents,
                          count: students.length,
                          color: theme.colorScheme.onSurfaceVariant,
                          valueKey: const ValueKey(
                            'todayAttendanceTotalStudents',
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.count,
    required this.color,
    required this.valueKey,
  });

  final String label;
  final int count;
  final Color color;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            key: valueKey,
            style: theme.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryError extends StatelessWidget {
  const _SummaryError({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Row(
      children: [
        Expanded(
          child: Text(message, style: TextStyle(color: errorColor)),
        ),
        TextButton(onPressed: onRetry, child: Text(retryLabel)),
      ],
    );
  }
}

class _EmptyStudents extends StatelessWidget {
  const _EmptyStudents({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        child: Column(
          children: [
            Icon(Icons.people_outline, size: 48, color: colors.primary),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context)!.noStudentsYet,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context)!.addFirstStudent,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurface.withValues(alpha: 0.72),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: Text(AppLocalizations.of(context)!.addStudent),
            ),
          ],
        ),
      ),
    );
  }
}

String _studentErrorMessage(AppLocalizations localizations, String message) =>
    switch (message) {
      'Could not load students.' => localizations.couldNotLoadStudents,
      'Could not add the student.' => localizations.couldNotAddStudent,
      'Could not update the student.' => localizations.couldNotUpdateStudent,
      'Could not delete the student.' => localizations.couldNotDeleteStudent,
      _ => message,
    };
