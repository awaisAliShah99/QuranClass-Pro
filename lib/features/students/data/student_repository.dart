import 'package:hifaz_tracker/features/students/domain/student.dart';
import 'package:sqflite/sqflite.dart';

class StudentRepository {
  const StudentRepository(this._database);

  final Database _database;

  Future<List<Student>> getAll() async {
    final rows = await _database.query(
      'students',
      orderBy: 'name COLLATE NOCASE ASC, id ASC',
    );
    return rows.map(Student.fromMap).toList();
  }

  Future<Student> insert(String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Name is required');
    }

    final now = DateTime.now();
    final id = await _database.insert('students', {
      'name': trimmedName,
      'created_at': now.millisecondsSinceEpoch,
      'updated_at': now.millisecondsSinceEpoch,
    });
    return Student(id: id, name: trimmedName, createdAt: now, updatedAt: now);
  }

  Future<Student> update(int id, String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Name is required');
    }

    final updatedAt = DateTime.now();
    final count = await _database.update(
      'students',
      {'name': trimmedName, 'updated_at': updatedAt.millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count == 0) {
      throw StateError('Student not found.');
    }

    final rows = await _database.query(
      'students',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return Student.fromMap(rows.single);
  }

  Future<void> delete(int id) async {
    await _database.delete('students', where: 'id = ?', whereArgs: [id]);
  }
}
