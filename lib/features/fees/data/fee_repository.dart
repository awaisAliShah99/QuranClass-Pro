import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';
import 'package:sqflite/sqflite.dart';

class FeeRepository {
  const FeeRepository(this._database);

  final Database _database;

  Future<List<FeeRecord>> getForMonth(DateTime month) async {
    final rows = await _database.query(
      'fee_records',
      where: 'fee_month = ?',
      whereArgs: [feeMonthKey(month)],
      orderBy: 'student_id ASC',
    );
    return rows.map(FeeRecord.fromMap).toList();
  }

  Future<List<FeeRecord>> getForMonthRange({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final rows = await _database.query(
      'fee_records',
      where: 'fee_month >= ? AND fee_month < ?',
      whereArgs: [feeMonthKey(startInclusive), feeMonthKey(endExclusive)],
      orderBy: 'fee_month ASC, student_id ASC',
    );
    return rows.map(FeeRecord.fromMap).toList();
  }

  Future<List<FeeRecord>> getForStudent(int studentId) async {
    final rows = await _database.query(
      'fee_records',
      where: 'student_id = ?',
      whereArgs: [studentId],
      orderBy: 'fee_month DESC',
    );
    return rows.map(FeeRecord.fromMap).toList();
  }

  Future<FeeRecord> save({
    required int studentId,
    required DateTime month,
    required FeeStatus status,
  }) {
    final monthKey = feeMonthKey(month);
    return _database.transaction((transaction) async {
      final existingRows = await transaction.query(
        'fee_records',
        where: 'student_id = ? AND fee_month = ?',
        whereArgs: [studentId, monthKey],
        limit: 1,
      );
      final now = DateTime.now();

      if (existingRows.isNotEmpty) {
        final id = existingRows.single['id']! as int;
        await transaction.update(
          'fee_records',
          {'status': status.name, 'updated_at': now.millisecondsSinceEpoch},
          where: 'id = ?',
          whereArgs: [id],
        );
        final updatedRows = await transaction.query(
          'fee_records',
          where: 'id = ?',
          whereArgs: [id],
          limit: 1,
        );
        return FeeRecord.fromMap(updatedRows.single);
      }

      final id = await transaction.insert('fee_records', {
        'student_id': studentId,
        'fee_month': monthKey,
        'status': status.name,
        'created_at': now.millisecondsSinceEpoch,
        'updated_at': now.millisecondsSinceEpoch,
      });
      return FeeRecord(
        id: id,
        studentId: studentId,
        month: monthOnly(month),
        status: status,
        createdAt: now,
        updatedAt: now,
      );
    });
  }
}
