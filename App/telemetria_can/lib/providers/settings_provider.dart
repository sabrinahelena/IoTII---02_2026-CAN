import 'package:flutter/foundation.dart';

import '../data/repositories/settings_repository.dart';

class SettingsProvider extends ChangeNotifier {
  final _repository = SettingsRepository();

  int _speedLimit = SettingsRepository.defaultSpeedLimit;
  bool _isLoading = false;

  int get speedLimit => _speedLimit;
  bool get isLoading => _isLoading;

  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    _speedLimit = await _repository.getSpeedLimit();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> setSpeedLimit(int value) async {
    _speedLimit = value;
    notifyListeners();
    await _repository.setSpeedLimit(value);
  }
}
