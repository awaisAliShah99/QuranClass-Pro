import 'package:flutter/foundation.dart';

import 'package:hifaz_tracker/features/onboarding/data/hafiz_profile_repository.dart';

class HafizProfileController extends ChangeNotifier {
  HafizProfileController(this._repository);

  final HafizProfileRepository _repository;
  String? _name;

  String? get name => _name;
  bool get hasName => _name?.isNotEmpty == true;

  Future<void> load() async {
    final savedName = (await _repository.loadName())?.trim();
    _name = savedName?.isNotEmpty == true ? savedName : null;
    notifyListeners();
  }

  Future<bool> saveName(String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return false;
    }

    await _repository.saveName(trimmedName);
    _name = trimmedName;
    notifyListeners();
    return true;
  }
}
