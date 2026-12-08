import 'package:flutter/material.dart';

/// Controla o modo de tema do app (claro/escuro/sistema). Fica num
/// `ChangeNotifierProvider` acima do `MaterialApp`, que lê [mode].
///
/// ```dart
/// // No MaterialApp:
/// themeMode: context.watch<ThemeController>().mode,
///
/// // Para alternar (passando o brilho atual da tela):
/// context.read<ThemeController>().toggle(Theme.of(context).brightness);
/// ```
class ThemeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;

  /// Modo atual (começa seguindo o sistema).
  ThemeMode get mode => _mode;

  /// Define o modo explicitamente.
  void setMode(ThemeMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
  }

  /// Alterna entre claro e escuro a partir do brilho atualmente exibido.
  void toggle(Brightness current) {
    _mode = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}
