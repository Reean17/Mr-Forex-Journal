import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../data/repositories/firestore_settings_repository.dart';

/// Pengaturan aplikasi yang disimpan secara online di Firestore.
class SettingsProvider extends ChangeNotifier {
  final FirestoreSettingsRepository _repo = FirestoreSettingsRepository();

  double _accountBalance = kDefaultAccountBalance;
  double _contractSize = kDefaultContractSize;
  double _riskPercent = kDefaultRiskPercent;
  String _currency = '\$';

  // Dark Mode menjadi tema awal aplikasi.
  ThemeMode _themeMode = ThemeMode.dark;

  bool _loaded = false;

  double get accountBalance => _accountBalance;
  double get contractSize => _contractSize;
  double get riskPercent => _riskPercent;
  String get currency => _currency;
  ThemeMode get themeMode => _themeMode;
  bool get loaded => _loaded;

  /// Memuat pengaturan dari Firestore.
  Future<void> load() async {
    _loaded = false;
    notifyListeners();

    try {
      _accountBalance = await _repo.getDouble(
        FirestoreSettingsRepository.kAccountBalance,
        kDefaultAccountBalance,
      );

      _contractSize = await _repo.getDouble(
        FirestoreSettingsRepository.kContractSize,
        kDefaultContractSize,
      );

      _riskPercent = await _repo.getDouble(
        FirestoreSettingsRepository.kRiskPercent,
        kDefaultRiskPercent,
      );

      _currency = await _repo.getString(
        FirestoreSettingsRepository.kCurrency,
        '\$',
      );

      final savedTheme = await _repo.getString(
        FirestoreSettingsRepository.kThemeMode,
        'dark',
      );

      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.name == savedTheme,
        orElse: () => ThemeMode.dark,
      );
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  Future<void> setThemeMode(ThemeMode value) async {
    _themeMode = value;
    notifyListeners();

    await _repo.set(
      FirestoreSettingsRepository.kThemeMode,
      value.name,
    );
  }

  Future<void> setAccountBalance(double value) async {
    _accountBalance = value;
    await _repo.setDouble(
      FirestoreSettingsRepository.kAccountBalance,
      value,
    );
    notifyListeners();
  }

  Future<void> setContractSize(double value) async {
    _contractSize = value;
    await _repo.setDouble(
      FirestoreSettingsRepository.kContractSize,
      value,
    );
    notifyListeners();
  }

  Future<void> setRiskPercent(double value) async {
    _riskPercent = value;
    await _repo.setDouble(
      FirestoreSettingsRepository.kRiskPercent,
      value,
    );
    notifyListeners();
  }

  Future<void> setCurrency(String value) async {
    _currency = value;
    await _repo.set(
      FirestoreSettingsRepository.kCurrency,
      value,
    );
    notifyListeners();
  }

  /// Nominal risiko yang disarankan per trade.
  double get suggestedRiskPerTrade => _accountBalance * (_riskPercent / 100);
}
