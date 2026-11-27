import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/features/onboarding/data/hafiz_profile_repository.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/state/hafiz_profile_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('repository saves and loads the Hafiz name', () async {
    final preferences = await SharedPreferences.getInstance();
    final repository = HafizProfileRepository(preferences);

    await repository.saveName('Hafiz Ahmad');

    expect(await repository.loadName(), 'Hafiz Ahmad');
  });

  test('controller trims valid names and rejects empty names', () async {
    final preferences = await SharedPreferences.getInstance();
    final controller = HafizProfileController(
      HafizProfileRepository(preferences),
    );
    await controller.load();

    expect(await controller.saveName('   '), isFalse);
    expect(controller.name, isNull);
    expect(preferences.getString('hafiz_name'), isNull);

    expect(await controller.saveName('  Hafiz Ahmad  '), isTrue);
    expect(controller.name, 'Hafiz Ahmad');
    expect(preferences.getString('hafiz_name'), 'Hafiz Ahmad');
  });
}
