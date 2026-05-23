import 'package:flutter/foundation.dart';
import '../services/app_lock_service.dart';

class AppLockProvider extends ChangeNotifier {
  bool _isLocked = false;
  bool _isEnabled = false;
  bool _biometricAvailable = false;
  bool _biometricPreferred = true;
  int _timeoutMinutes = 5;
  bool _dailyReminderEnabled = false;

  bool get isLocked => _isLocked;
  bool get isEnabled => _isEnabled;
  bool get biometricAvailable => _biometricAvailable;
  bool get biometricPreferred => _biometricPreferred;
  int get timeoutMinutes => _timeoutMinutes;
  bool get dailyReminderEnabled => _dailyReminderEnabled;

  AppLockProvider() {
    _init();
  }

  Future<void> _init() async {
    _isEnabled = await AppLockService.isLockEnabled();
    _biometricAvailable = await AppLockService.isBiometricAvailable();
    _biometricPreferred = await AppLockService.isBiometricPreferred();
    _timeoutMinutes = await AppLockService.getLockTimeout();
    _dailyReminderEnabled = await AppLockService.isDailyReminderEnabled();
    notifyListeners();

    if (_isEnabled) {
      _isLocked = await AppLockService.isLockRequired();
      notifyListeners();
    }
  }

  Future<void> setEnabled(bool enabled) async {
    await AppLockService.setLockEnabled(enabled);
    _isEnabled = enabled;
    _isLocked = enabled;
    notifyListeners();
  }

  Future<void> setBiometricPreferred(bool value) async {
    await AppLockService.setBiometricPreferred(value);
    _biometricPreferred = value;
    notifyListeners();
  }

  Future<void> setTimeoutMinutes(int minutes) async {
    await AppLockService.setLockTimeout(minutes);
    _timeoutMinutes = minutes;
    notifyListeners();
  }

  Future<void> setDailyReminder(bool enabled) async {
    await AppLockService.setDailyReminder(enabled);
    _dailyReminderEnabled = enabled;
    notifyListeners();
  }

  Future<AppLockResult> authenticate() async {
    final result = _biometricPreferred && _biometricAvailable
        ? await AppLockService.authenticateWithBiometric()
        : AppLockResult.notAvailable;
    return result;
  }

  Future<bool> verifyPin(String pin) async {
    final ok = await AppLockService.verifyPin(pin);
    if (ok) unlock();
    return ok;
  }

  Future<bool> setupPin(String pin) async {
    await AppLockService.setupPin(pin);
    return true;
  }

  Future<bool> hasPin() => AppLockService.hasPin();

  void lock() {
    if (_isEnabled) {
      _isLocked = true;
      notifyListeners();
    }
  }

  void unlock() {
    _isLocked = false;
    AppLockService.recordForeground();
    notifyListeners();
  }

  Future<void> onAppResumed() async {
    if (!_isEnabled) return;
    _isLocked = await AppLockService.isLockRequired();
    notifyListeners();
  }

  Future<void> onAppPaused() async {
    await AppLockService.recordForeground();
  }
}
