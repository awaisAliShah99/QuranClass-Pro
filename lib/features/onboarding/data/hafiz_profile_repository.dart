import 'package:shared_preferences/shared_preferences.dart';

class HafizProfileRepository {
  const HafizProfileRepository(this._preferences);

  static const _nameKey = 'hafiz_name';

  final SharedPreferences _preferences;

  Future<String?> loadName() async => _preferences.getString(_nameKey);

  Future<void> saveName(String name) async {
    final saved = await _preferences.setString(_nameKey, name);
    if (!saved) {
      throw StateError('Could not save the Hafiz name.');
    }
  }
}
