import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:sqflite/sqflite.dart';

class AttendanceRepository {
  const AttendanceRepository(this._database);

  final Database _database;

  Future<List<Attendance>> getForDate(DateTime date) async {
    final rows = await _database.query(
      'attendance',
      where: 'attendance_date = ?',
      whereArgs: [attendanceDateKey(date)],
      orderBy: 'student_id ASC',
    );
    return rows.map(Attendance.fromMap).toList();
  }

  Future<List<Attendance>> getForStudent(int studentId) async {
    final rows = await _database.query(
      'attendance',
      where: 'student_id = ?',
      whereArgs: [studentId],
      orderBy: 'attendance_date DESC',
    );
    return rows.map(Attendance.fromMap).toList();
  }

  Future<List<Attendance>> getForDateRange({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final rows = await _database.query(
      'attendance',
      where: 'attendance_date >= ? AND attendance_date < ?',
      whereArgs: [
        attendanceDateKey(startInclusive),
        attendanceDateKey(endExclusive),
      ],
      orderBy: 'attendance_date ASC, student_id ASC',
    );
    return rows.map(Attendance.fromMap).toList();
  }

  Future<Attendance> save({
    required int studentId,
    required DateTime date,
    required AttendanceStatus status,
  }) {
    final dateKey = attendanceDateKey(date);
    return _database.transaction((transaction) async {
      final existingRows = await transaction.query(
        'attendance',
        where: 'student_id = ? AND attendance_date = ?',
        whereArgs: [studentId, dateKey],
        limit: 1,
      );
      final now = DateTime.now();

      if (existingRows.isNotEmpty) {
        final id = existingRows.single['id']! as int;
        await transaction.update(
          'attendance',
          {'status': status.name, 'updated_at': now.millisecondsSinceEpoch},
          where: 'id = ?',
          whereArgs: [id],
        );
        final updatedRows = await transaction.query(
          'attendance',
          where: 'id = ?',
          whereArgs: [id],
          limit: 1,
        );
        return Attendance.fromMap(updatedRows.single);
      }

      final id = await transaction.insert('attendance', {
        'student_id': studentId,
        'attendance_date': dateKey,
        'status': status.name,
        'created_at': now.millisecondsSinceEpoch,
        'updated_at': now.millisecondsSinceEpoch,
      });
      return Attendance(
        id: id,
        studentId: studentId,
        date: dateOnly(date),
        status: status,
        createdAt: now,
        updatedAt: now,
      );
    });
  }
}
