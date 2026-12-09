import 'package:flutter/material.dart';

/// Paleta de cores do Cleanstack, com variação light/dark.
///
/// Uso dentro dos widgets:
/// ```dart
/// final colors = AppColors.of(context);
/// Container(color: colors.surface);
/// ```
@immutable
class AppColors {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.appBar,
    required this.onAppBar,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
    required this.priorityCritical,
    required this.onPriorityCritical,
    required this.priorityHigh,
    required this.onPriorityHigh,
    required this.priorityMedium,
    required this.onPriorityMedium,
    required this.priorityLow,
    required this.onPriorityLow,
    required this.priorityMinimal,
    required this.onPriorityMinimal,
    required this.done,
    required this.onDone,
  });

  /// Cor principal (botões, destaques, item ativo).
  final Color primary;

  /// Texto/ícone sobre [primary]. Preto: branco sobre o turquesa não tem contraste.
  final Color onPrimary;

  /// Turquesa de apoio para links, linhas e barras de gráfico.
  final Color secondary;
  final Color onSecondary;

  /// Fundo da tela.
  final Color background;

  /// Fundo de cards, campos, superfícies elevadas.
  final Color surface;

  /// Áreas dentro de cards (blocos internos, trilhos de barras).
  final Color surfaceVariant;

  /// Barra superior com o logo (preta nos dois modos).
  final Color appBar;
  final Color onAppBar;

  final Color textPrimary;
  final Color textSecondary;

  /// Bordas e divisores.
  final Color border;

  final Color success;
  final Color warning;
  final Color error;

  // Níveis de prioridade (pontuação 0–100). Iguais nos dois modos. O texto
  // é sempre escuro: é o que tem mais contraste com todas as faixas.
  final Color priorityCritical; // 80–100
  final Color onPriorityCritical;
  final Color priorityHigh; // 60–79
  final Color onPriorityHigh;
  final Color priorityMedium; // 40–59
  final Color onPriorityMedium;
  final Color priorityLow; // 20–39
  final Color onPriorityLow;
  final Color priorityMinimal; // 0–19 (mesmo turquesa da marca)
  final Color onPriorityMinimal;

  /// Itens concluídos: cinza neutro, igual nos dois modos. Claro o bastante
  /// para o texto escuro e para se destacar do fundo claro.
  final Color done;
  final Color onDone;

  /// Retorna a paleta certa conforme o tema ativo (light ou dark).
  static AppColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  /// Cor de fundo do nível a partir da pontuação (0–100).
  Color priorityColor(int score) {
    if (score >= 80) return priorityCritical;
    if (score >= 60) return priorityHigh;
    if (score >= 40) return priorityMedium;
    if (score >= 20) return priorityLow;
    return priorityMinimal;
  }

  /// Cor do texto sobre o fundo do nível.
  Color onPriorityColor(int score) {
    if (score >= 80) return onPriorityCritical;
    if (score >= 60) return onPriorityHigh;
    if (score >= 40) return onPriorityMedium;
    if (score >= 20) return onPriorityLow;
    return onPriorityMinimal;
  }

  // --- Paleta LIGHT ---
  static const AppColors light = AppColors(
    primary: Color(0xFF01D0C1),
    onPrimary: Color(0xFF0A0A0A),
    secondary: Color(0xFF007A70),
    onSecondary: Color(0xFFFFFFFF),
    background: Color(0xFFF5F5F5),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFFAFAFA),
    appBar: Color(0xFF0A0A0A),
    onAppBar: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF111111),
    textSecondary: Color(0xFF555555),
    border: Color(0xFFE5E5E5),
    success: Color(0xFF16A34A),
    warning: Color(0xFFB45309),
    error: Color(0xFFD32F2F),
    priorityCritical: Color(0xFFE51622),
    onPriorityCritical: Color(0xFF111111),
    priorityHigh: Color(0xFFF97316),
    onPriorityHigh: Color(0xFF111111),
    priorityMedium: Color(0xFFEAB308),
    onPriorityMedium: Color(0xFF111111),
    priorityLow: Color(0xFF16A34A),
    onPriorityLow: Color(0xFF111111),
    priorityMinimal: Color(0xFF01D0C1),
    onPriorityMinimal: Color(0xFF111111),
    done: Color(0xFF8A8A93),
    onDone: Color(0xFF111111),
  );

  // --- Paleta DARK ---
  static const AppColors dark = AppColors(
    primary: Color(0xFF01D0C1),
    onPrimary: Color(0xFF0A0A0A),
    secondary: Color(0xFF5EEAD4),
    onSecondary: Color(0xFF0A0A0A),
    background: Color(0xFF121214),
    surface: Color(0xFF1C1C1F),
    surfaceVariant: Color(0xFF18181B),
    appBar: Color(0xFF0A0A0A),
    onAppBar: Color(0xFFFFFFFF),
    textPrimary: Color(0xFFF5F5F5),
    textSecondary: Color(0xFFA1A1AA),
    border: Color(0xFF2A2A2E),
    success: Color(0xFF22C55E),
    warning: Color(0xFFFACC15),
    error: Color(0xFFFF5A60),
    priorityCritical: Color(0xFFE51622),
    onPriorityCritical: Color(0xFF111111),
    priorityHigh: Color(0xFFF97316),
    onPriorityHigh: Color(0xFF111111),
    priorityMedium: Color(0xFFEAB308),
    onPriorityMedium: Color(0xFF111111),
    priorityLow: Color(0xFF16A34A),
    onPriorityLow: Color(0xFF111111),
    priorityMinimal: Color(0xFF01D0C1),
    onPriorityMinimal: Color(0xFF111111),
    done: Color(0xFF8A8A93),
    onDone: Color(0xFF111111),
  );
}