import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/core/database/app_database.dart';
import 'package:hifaz_tracker/features/students/data/student_repository.dart';
import 'package:hifaz_tracker/features/students/presentation/state/student_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'student repository performs SQLite CRUD and allows duplicate names',
    () async {
      final database = await AppDatabase.open(
        factory: databaseFactoryFfi,
        filePath: inMemoryDatabasePath,
      );
      final repository = StudentRepository(database);

      final first = await repository.insert('  Ali Hassan  ');
      final second = await repository.insert('Ali Hassan');
      expect(first.name, 'Ali Hassan');
      expect(second.name, 'Ali Hassan');
      expect((await repository.getAll()).length, 2);

      final updated = await repository.update(first.id, '  Ali Yusuf  ');
      expect(updated.name, 'Ali Yusuf');
      expect(
        (await repository.getAll()).map((student) => student.name),
        containsAll(['Ali Hassan', 'Ali Yusuf']),
      );

      await repository.delete(second.id);
      expect((await repository.getAll()).map((student) => student.name), [
        'Ali Yusuf',
      ]);

      await database.close();
    },
  );

  test('controller trims names and rejects empty names', () async {
    final database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      filePath: inMemoryDatabasePath,
    );
    final controller = StudentController(StudentRepository(database));
    await controller.load();

    expect(await controller.addStudent('   '), isFalse);
    expect(controller.students, isEmpty);

    expect(await controller.addStudent('  Ahmad  '), isTrue);
    expect(controller.students.single.name, 'Ahmad');

    expect(
      await controller.updateStudent(controller.students.single.id, '  '),
      isFalse,
    );
    expect(
      await controller.updateStudent(
        controller.students.single.id,
        '  Ahmad Raza  ',
      ),
      isTrue,
    );
    expect(controller.students.single.name, 'Ahmad Raza');

    expect(
      await controller.deleteStudent(controller.students.single.id),
      isTrue,
    );
    expect(controller.students, isEmpty);

    await database.close();
  });

  test('controller loads persisted students', () async {
    final database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      filePath: inMemoryDatabasePath,
    );
    final repository = StudentRepository(database);
    await repository.insert('Usman');

    final controller = StudentController(repository);
    await controller.load();

    expect(controller.students.map((student) => student.name), ['Usman']);

    await database.close();
  });
}
