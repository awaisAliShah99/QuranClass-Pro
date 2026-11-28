import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/core/database/app_database.dart';
import 'package:hifaz_tracker/features/fees/data/fee_repository.dart';
import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';
import 'package:hifaz_tracker/features/fees/presentation/state/fee_controller.dart';
import 'package:hifaz_tracker/features/students/data/student_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'switches months and persists fee statuses without duplicates',
    () async {
      final database = await AppDatabase.open(
        factory: databaseFactoryFfi,
        filePath: inMemoryDatabasePath,
      );
      try {
        final student = await StudentRepository(database).insert('Ali');
        final repository = FeeRepository(database);
        final controller = FeeController(repository);
        final current = monthOnly(DateTime.now());
        final previous = DateTime(current.year, current.month - 1);

        expect(controller.selectedMonth, current);
        await controller.selectMonth(current);
        expect(controller.statuses, isEmpty);
        expect(await controller.saveStatus(student.id, FeeStatus.paid), isTrue);

        await controller.selectMonth(previous);
        expect(controller.statuses, isEmpty);
        expect(
          await controller.saveStatus(student.id, FeeStatus.unpaid),
          isTrue,
        );

        await controller.selectMonth(current);
        expect(controller.statuses[student.id], FeeStatus.paid);
        await controller.saveStatus(student.id, FeeStatus.unpaid);
        await controller.saveStatus(student.id, FeeStatus.paid);
        expect(controller.statuses[student.id], FeeStatus.paid);

        final currentHistory = (await repository.getForStudent(student.id))
            .where(
              (record) => feeMonthKey(record.month) == feeMonthKey(current),
            )
            .toList();
        expect(currentHistory, hasLength(1));
        expect((await repository.getForStudent(student.id)).length, 2);
      } finally {
        await database.close();
      }
    },
  );

  test(
    'removing a deleted student clears fee cache only for that student',
    () async {
      final controller = FeeController.empty();
      await controller.saveStatus(1, FeeStatus.paid);
      await controller.saveStatus(2, FeeStatus.unpaid);

      controller.removeStudentCache(1);

      expect(controller.statuses, {2: FeeStatus.unpaid});
      expect(controller.statuses.containsKey(1), isFalse);
    },
  );
}
