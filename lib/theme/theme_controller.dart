import 'package:flutter/material.dart';

/// Holds the chosen theme (System / Light / Dark) for this session.
class ThemeController extends ChangeNotifier {
  ThemeController._();
  static final ThemeController instance = ThemeController._();

  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;

  Future<void> load() async {}

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
  }

  /// Quick switch used by the sun/moon button.
  Future<void> toggle(Brightness current) =>
      setMode(current == Brightness.dark ? ThemeMode.light : ThemeMode.dark);
}