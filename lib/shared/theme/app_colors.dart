import 'package:flutter/material.dart';

/// Paleta de cores do Cleanstack, com variação light/dark.
///
/// É uma [ThemeExtension] registrada no `ThemeData`: na troca de tema, ela
/// é interpolada junto com as cores do Material, e a transição sai suave.
///
/// Uso dentro dos widgets:
/// ```dart
/// final colors = AppColors.of(context);
/// Container(color: colors.surface);
/// ```
class AppColors extends ThemeExtension<AppColors> {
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

  /// Paleta do tema ativo. Durante a troca de tema, é a mistura das duas.
  static AppColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  /// A paleta é fixa por tema; não há o que trocar campo a campo.
  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color Function(AppColors palette) color) =>
        Color.lerp(color(this), color(other), t)!;

    return AppColors(
      primary: mix((p) => p.primary),
      onPrimary: mix((p) => p.onPrimary),
      secondary: mix((p) => p.secondary),
      onSecondary: mix((p) => p.onSecondary),
      background: mix((p) => p.background),
      surface: mix((p) => p.surface),
      surfaceVariant: mix((p) => p.surfaceVariant),
      appBar: mix((p) => p.appBar),
      onAppBar: mix((p) => p.onAppBar),
      textPrimary: mix((p) => p.textPrimary),
      textSecondary: mix((p) => p.textSecondary),
      border: mix((p) => p.border),
      success: mix((p) => p.success),
      warning: mix((p) => p.warning),
      error: mix((p) => p.error),
      priorityCritical: mix((p) => p.priorityCritical),
      onPriorityCritical: mix((p) => p.onPriorityCritical),
      priorityHigh: mix((p) => p.priorityHigh),
      onPriorityHigh: mix((p) => p.onPriorityHigh),
      priorityMedium: mix((p) => p.priorityMedium),
      onPriorityMedium: mix((p) => p.onPriorityMedium),
      priorityLow: mix((p) => p.priorityLow),
      onPriorityLow: mix((p) => p.onPriorityLow),
      priorityMinimal: mix((p) => p.priorityMinimal),
      onPriorityMinimal: mix((p) => p.onPriorityMinimal),
      done: mix((p) => p.done),
      onDone: mix((p) => p.onDone),
    );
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
