import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/core/database/app_database.dart';
import 'package:hifaz_tracker/features/attendance/data/attendance_repository.dart';
import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/fees/data/fee_repository.dart';
import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';
import 'package:hifaz_tracker/features/reports/data/reports_repository.dart';
import 'package:hifaz_tracker/features/reports/presentation/state/reports_controller.dart';
import 'package:hifaz_tracker/features/students/data/student_repository.dart';
import 'package:hifaz_tracker/features/students/domain/student.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('loads SQLite-backed reports and switches selected month', () async {
    final database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      filePath: inMemoryDatabasePath,
    );
    try {
      final students = StudentRepository(database);
      final attendance = AttendanceRepository(database);
      final fees = FeeRepository(database);
      final first = await students.insert('Ali');
      await students.insert('Usman');
      final currentMonth = DateTime.now();
      final monthStart = DateTime(currentMonth.year, currentMonth.month);
      await attendance.save(
        studentId: first.id,
        date: monthStart.add(const Duration(days: 1)),
        status: AttendanceStatus.present,
      );
      await attendance.save(
        studentId: first.id,
        date: monthStart.add(const Duration(days: 2)),
        status: AttendanceStatus.leave,
      );
      await fees.save(
        studentId: first.id,
        month: monthStart,
        status: FeeStatus.paid,
      );

      final controller = ReportsController(
        ReportsRepository(
          students: students,
          attendance: attendance,
          fees: fees,
        ),
      );
      await controller.refresh();

      expect(controller.errorMessage, isNull);
      expect(controller.students.map((student) => student.name), [
        'Ali',
        'Usman',
      ]);
      expect(controller.individualReport!.counts.present, 1);
      expect(controller.individualReport!.counts.leave, 1);
      expect(controller.overallReport!.totalStudents, 2);
      expect(controller.overallReport!.counts.markedTotal, 2);
      expect(controller.feesReport!.counts.paid, 1);
      expect(controller.feesReport!.counts.unpaid, 1);
      expect(await controller.getFeeHistory(first.id), hasLength(1));

      controller.selectSection(ReportsSection.fees);
      controller.selectMonth(DateTime(monthStart.year, monthStart.month - 1));
      expect(controller.selectedSection, ReportsSection.fees);
      expect(controller.feesReport!.counts.paid, 0);
      expect(controller.feesReport!.counts.unpaid, 2);
    } finally {
      await database.close();
    }
  });

  test('repository range queries include start and exclude end', () async {
    final database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      filePath: inMemoryDatabasePath,
    );
    try {
      final student = await StudentRepository(database).insert('Ali');
      final attendance = AttendanceRepository(database);
      final fees = FeeRepository(database);
      await attendance.save(
        studentId: student.id,
        date: DateTime(2026, 10, 31),
        status: AttendanceStatus.present,
      );
      await attendance.save(
        studentId: student.id,
        date: DateTime(2026, 11, 1),
        status: AttendanceStatus.absent,
      );
      await fees.save(
        studentId: student.id,
        month: DateTime(2026, 10),
        status: FeeStatus.paid,
      );
      await fees.save(
        studentId: student.id,
        month: DateTime(2026, 11),
        status: FeeStatus.unpaid,
      );

      final attendanceRecords = await attendance.getForDateRange(
        startInclusive: DateTime(2026, 11, 1),
        endExclusive: DateTime(2026, 12, 1),
      );
      final feeRecords = await fees.getForMonthRange(
        startInclusive: DateTime(2026, 11),
        endExclusive: DateTime(2026, 12),
      );

      expect(attendanceRecords.map((record) => record.date), [
        DateTime(2026, 11, 1),
      ]);
      expect(feeRecords.map((record) => record.month), [DateTime(2026, 11)]);
    } finally {
      await database.close();
    }
  });

  test('controller reports query errors without hiding the state', () async {
    final database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      filePath: inMemoryDatabasePath,
    );
    final controller = ReportsController(
      ReportsRepository(
        students: StudentRepository(database),
        attendance: AttendanceRepository(database),
        fees: FeeRepository(database),
      ),
    );
    await database.close();

    await controller.refresh();

    expect(controller.isLoading, isFalse);
    expect(controller.errorMessage, 'Could not load reports.');
  });

  test(
    'removing a deleted student rebuilds reports without that student',
    () async {
      final database = await AppDatabase.open(
        factory: databaseFactoryFfi,
        filePath: inMemoryDatabasePath,
      );
      try {
        final students = StudentRepository(database);
        final attendance = AttendanceRepository(database);
        final fees = FeeRepository(database);
        final deleted = await students.insert('Ali');
        final retained = await students.insert('Usman');
        final month = monthOnly(DateTime.now());

        await attendance.save(
          studentId: deleted.id,
          date: month,
          status: AttendanceStatus.present,
        );
        await attendance.save(
          studentId: retained.id,
          date: month,
          status: AttendanceStatus.absent,
        );
        await fees.save(
          studentId: deleted.id,
          month: month,
          status: FeeStatus.paid,
        );
        await fees.save(
          studentId: retained.id,
          month: month,
          status: FeeStatus.unpaid,
        );

        final controller = ReportsController(
          ReportsRepository(
            students: students,
            attendance: attendance,
            fees: fees,
          ),
        );
        await controller.refresh();

        await students.delete(deleted.id);
        controller.removeStudentCache(deleted.id);

        expect(controller.students.map((student) => student.id), [retained.id]);
        expect(
          controller.overallReport!.studentMetrics.map(
            (metric) => metric.student.id,
          ),
          [retained.id],
        );
        expect(
          controller.feesReport!.studentStatuses.map(
            (status) => status.student.id,
          ),
          [retained.id],
        );
        expect(controller.overallReport!.counts.present, 0);
        expect(controller.overallReport!.counts.absent, 1);
        expect(controller.feesReport!.counts.paid, 0);
        expect(controller.feesReport!.counts.unpaid, 1);
      } finally {
        await database.close();
      }
    },
  );

  test('deletion invalidates an in-flight reports refresh', () async {
    final studentsLoad = Completer<List<Student>>();
    final repository = _DelayedReportsRepository(studentsLoad);
    final controller = ReportsController(repository);
    final now = DateTime(2026, 11, 27);
    final deleted = Student(id: 1, name: 'Ali', createdAt: now, updatedAt: now);
    final retained = Student(
      id: 2,
      name: 'Usman',
      createdAt: now,
      updatedAt: now,
    );

    final refresh = controller.refresh();
    controller.removeStudentCache(deleted.id);
    studentsLoad.complete([deleted, retained]);
    await refresh;

    expect(controller.students.map((student) => student.id), isEmpty);
  });
}

class _DelayedReportsRepository extends ReportsRepository {
  _DelayedReportsRepository(this.studentsLoad) : super.empty();

  final Completer<List<Student>> studentsLoad;

  @override
  Future<List<Student>> getStudents() => studentsLoad.future;

  @override
  Future<List<Attendance>> getAttendance({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async => const [];

  @override
  Future<List<FeeRecord>> getFees({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async => const [];
}
