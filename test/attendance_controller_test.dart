import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/core/database/app_database.dart';
import 'package:hifaz_tracker/features/attendance/data/attendance_repository.dart';
import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/attendance/presentation/state/attendance_controller.dart';
import 'package:hifaz_tracker/features/students/data/student_repository.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'today summary loads explicit statuses and ignores other dates',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'hifaz_attendance_summary_',
      );
      try {
        final database = await AppDatabase.open(
          factory: databaseFactoryFfi,
          filePath: path.join(directory.path, 'test.db'),
        );
        try {
          final students = StudentRepository(database);
          final attendance = AttendanceRepository(database);
          final presentStudent = await students.insert('Present');
          final absentStudent = await students.insert('Absent');
          final leaveStudent = await students.insert('Leave');
          final unmarkedStudent = await students.insert('Unmarked');
          final today = dateOnly(DateTime.now());
          final yesterday = today.subtract(const Duration(days: 1));

          await attendance.save(
            studentId: presentStudent.id,
            date: today,
            status: AttendanceStatus.present,
          );
          await attendance.save(
            studentId: absentStudent.id,
            date: today,
            status: AttendanceStatus.absent,
          );
          await attendance.save(
            studentId: leaveStudent.id,
            date: today,
            status: AttendanceStatus.leave,
          );
          await attendance.save(
            studentId: unmarkedStudent.id,
            date: yesterday,
            status: AttendanceStatus.absent,
          );

          final controller = AttendanceController(attendance);
          await Future.wait([
            controller.ensureTodayLoaded(),
            controller.ensureTodayLoaded(),
          ]);
          expect(controller.todayStatuses, {
            presentStudent.id: AttendanceStatus.present,
            absentStudent.id: AttendanceStatus.absent,
            leaveStudent.id: AttendanceStatus.leave,
          });
          expect(
            controller.todayStatuses!.containsKey(unmarkedStudent.id),
            isFalse,
          );

          await controller.selectDate(today);
          expect(
            await controller.saveStatus(
              presentStudent.id,
              AttendanceStatus.absent,
            ),
            isTrue,
          );
          expect(controller.todayStatuses, {
            presentStudent.id: AttendanceStatus.absent,
            absentStudent.id: AttendanceStatus.absent,
            leaveStudent.id: AttendanceStatus.leave,
          });

          await controller.selectDate(yesterday);
          expect(
            await controller.saveStatus(
              unmarkedStudent.id,
              AttendanceStatus.present,
            ),
            isTrue,
          );
          expect(controller.todayStatuses, {
            presentStudent.id: AttendanceStatus.absent,
            absentStudent.id: AttendanceStatus.absent,
            leaveStudent.id: AttendanceStatus.leave,
          });
        } finally {
          await database.close();
        }
      } finally {
        await directory.delete(recursive: true);
      }
    },
  );

  test(
    'today summary represents no attendance as an empty status map',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'hifaz_empty_attendance_summary_',
      );
      try {
        final database = await AppDatabase.open(
          factory: databaseFactoryFfi,
          filePath: path.join(directory.path, 'test.db'),
        );
        try {
          final controller = AttendanceController(
            AttendanceRepository(database),
          );
          await controller.ensureTodayLoaded();

          expect(controller.todayStatuses, isEmpty);
          expect(controller.todayErrorMessage, isNull);
        } finally {
          await database.close();
        }
      } finally {
        await directory.delete(recursive: true);
      }
    },
  );

  test(
    'removing a deleted student clears attendance caches only for that student',
    () async {
      final controller = AttendanceController.empty();
      await controller.saveStatus(1, AttendanceStatus.present);
      await controller.saveStatus(2, AttendanceStatus.absent);

      controller.removeStudentCache(1);

      expect(controller.statuses, {2: AttendanceStatus.absent});
      expect(controller.todayStatuses?[2], AttendanceStatus.absent);
      expect(controller.todayStatuses?.containsKey(1), isFalse);
    },
  );

  test(
    'selecting dates loads saved statuses and edits without duplicates',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'hifaz_attendance_controller_',
      );
      try {
        final database = await AppDatabase.open(
          factory: databaseFactoryFfi,
          filePath: path.join(directory.path, 'test.db'),
        );
        try {
          final student = await StudentRepository(database).insert('Ali');
          final repository = AttendanceRepository(database);
          final controller = AttendanceController(repository);
          final today = dateOnly(DateTime.now());
          final previousDate = today.subtract(const Duration(days: 1));

          expect(controller.selectedDate, today);
          await controller.selectDate(today);
          expect(controller.statuses, isEmpty);
          expect(
            await controller.saveStatus(student.id, AttendanceStatus.present),
            isTrue,
          );

          await controller.selectDate(previousDate);
          expect(controller.statuses, isEmpty);
          expect(
            await controller.saveStatus(student.id, AttendanceStatus.leave),
            isTrue,
          );

          await controller.selectDate(today);
          expect(controller.statuses[student.id], AttendanceStatus.present);
          await controller.selectDate(previousDate);
          expect(controller.statuses[student.id], AttendanceStatus.leave);
          expect(
            await controller.saveStatus(student.id, AttendanceStatus.absent),
            isTrue,
          );

          final history = await repository.getForStudent(student.id);
          expect(history, hasLength(2));
          expect(history.map((record) => record.status), [
            AttendanceStatus.present,
            AttendanceStatus.absent,
          ]);
          expect(await repository.getForDate(previousDate), hasLength(1));
        } finally {
          await database.close();
        }
      } finally {
        await directory.delete(recursive: true);
      }
    },
  );

  test('deletion invalidates an in-flight attendance date load', () async {
    final dateLoad = Completer<List<Attendance>>();
    final database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      filePath: inMemoryDatabasePath,
    );
    try {
      final repository = _DelayedAttendanceRepository(
        database,
        dateLoad: dateLoad,
      );
      final controller = AttendanceController(repository);

      final load = controller.selectDate(DateTime(2026, 11, 27));
      controller.removeStudentCache(1);
      dateLoad.complete([
        _attendanceRecord(1, AttendanceStatus.present),
        _attendanceRecord(2, AttendanceStatus.absent),
      ]);
      await load;

      expect(controller.statuses.containsKey(1), isFalse);
    } finally {
      await database.close();
    }
  });

  test('deletion invalidates an in-flight attendance today load', () async {
    final todayLoad = Completer<List<Attendance>>();
    final database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      filePath: inMemoryDatabasePath,
    );
    try {
      final repository = _DelayedAttendanceRepository(
        database,
        dateLoad: todayLoad,
      );
      final controller = AttendanceController(repository);

      final load = controller.ensureTodayLoaded();
      controller.removeStudentCache(1);
      todayLoad.complete([
        _attendanceRecord(1, AttendanceStatus.present),
        _attendanceRecord(2, AttendanceStatus.leave),
      ]);
      await load;

      expect(controller.todayStatuses?.containsKey(1) != true, isTrue);
    } finally {
      await database.close();
    }
  });

  test('deletion invalidates an in-flight attendance status save', () async {
    final saveLoad = Completer<Attendance>();
    final database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      filePath: inMemoryDatabasePath,
    );
    try {
      final repository = _DelayedAttendanceRepository(
        database,
        saveLoad: saveLoad,
      );
      final controller = AttendanceController(repository);

      final save = controller.saveStatus(1, AttendanceStatus.present);
      controller.removeStudentCache(1);
      saveLoad.complete(_attendanceRecord(1, AttendanceStatus.present));
      expect(await save, isTrue);

      expect(controller.statuses.containsKey(1), isFalse);
    } finally {
      await database.close();
    }
  });
}

Attendance _attendanceRecord(int studentId, AttendanceStatus status) {
  final date = DateTime(2026, 11, 27);
  return Attendance(
    id: studentId,
    studentId: studentId,
    date: date,
    status: status,
    createdAt: date,
    updatedAt: date,
  );
}

class _DelayedAttendanceRepository extends AttendanceRepository {
  _DelayedAttendanceRepository(super.database, {this.dateLoad, this.saveLoad});

  final Completer<List<Attendance>>? dateLoad;
  final Completer<Attendance>? saveLoad;

  @override
  Future<List<Attendance>> getForDate(DateTime date) {
    return dateLoad?.future ?? super.getForDate(date);
  }

  @override
  Future<Attendance> save({
    required int studentId,
    required DateTime date,
    required AttendanceStatus status,
  }) {
    return saveLoad?.future ??
        super.save(studentId: studentId, date: date, status: status);
  }
}
