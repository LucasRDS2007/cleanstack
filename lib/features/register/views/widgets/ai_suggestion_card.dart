import 'package:cleanstack/features/register/controllers/register_controller.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Card "Classificar com IA": convite, carregamento, sugestão aplicada ou
/// falha.
class AiSuggestionCard extends StatelessWidget {
  const AiSuggestionCard({
    super.key,
    required this.state,
    required this.reason,
    required this.hasInput,
    required this.canSuggest,
    required this.onSuggest,
    required this.onUndo,
  });

  final AiSuggestionState state;
  final String? reason;

  /// Se título e descrição estão preenchidos. Sem eles, o botão nem aparece.
  final bool hasInput;
  final bool canSuggest;
  final VoidCallback onSuggest;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Container(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          colors.primary.withValues(alpha: 0.1),
          colors.surface,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.primary, width: 1.5),
      ),
      padding: const EdgeInsets.all(16),
      child: AnimatedSize(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Semantics(
          liveRegion: true,
          child: switch (state) {
            AiSuggestionState.idle => _Invite(
              hasInput: hasInput,
              canSuggest: canSuggest,
              onSuggest: onSuggest,
            ),
            AiSuggestionState.failed => _Invite(
              hasInput: hasInput,
              canSuggest: canSuggest,
              onSuggest: onSuggest,
              failed: true,
            ),
            AiSuggestionState.loading => const _Loading(),
            AiSuggestionState.applied => _Applied(
              reason: reason ?? '',
              canSuggest: canSuggest,
              onSuggest: onSuggest,
              onUndo: onUndo,
            ),
          },
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppColors.of(context).secondary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Icon(icon, size: 22, color: color)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: AppColors.of(context).textPrimary,
        height: 1.45,
      ),
    );
  }
}

class _Invite extends StatelessWidget {
  const _Invite({
    required this.hasInput,
    required this.canSuggest,
    required this.onSuggest,
    this.failed = false,
  });

  final bool hasInput;
  final bool canSuggest;
  final VoidCallback onSuggest;

  /// Se a última tentativa falhou.
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        failed
            ? _Title(
                icon: Icons.error_outline_rounded,
                text: 'Não foi possível fazer a requisição para a IA',
                color: colors.error,
              )
            : const _Title(
                icon: Icons.auto_awesome_outlined,
                text: 'Classificar com IA',
              ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 32),
          child: _Body(
            failed
                ? 'Tente de novo em instantes ou classifique manualmente.'
                : 'Lê o título e a descrição e sugere impacto, risco e '
                      'esforço. Você pode ajustar depois.',
          ),
        ),
        const SizedBox(height: 14),
        if (hasInput)
          FilledButton.icon(
            onPressed: canSuggest ? onSuggest : null,
            icon: const Icon(Icons.auto_awesome_outlined, size: 18),
            label: Text(
              failed ? 'Tentar de novo' : 'Sugerir classificação',
              textAlign: TextAlign.center,
            ),
          )
        else
          Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.edit_note_rounded,
                    size: 22,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Preencha o título e a descrição para pedir uma '
                    'sugestão.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Row(
      children: [
        SizedBox.square(
          dimension: 28,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: colors.primary,
            semanticsLabel: 'Carregando sugestão',
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Analisando a descrição…',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colors.secondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Isso leva alguns segundos.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Applied extends StatelessWidget {
  const _Applied({
    required this.reason,
    required this.canSuggest,
    required this.onSuggest,
    required this.onUndo,
  });

  final String reason;
  final bool canSuggest;
  final VoidCallback onSuggest;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final buttonStyle = OutlinedButton.styleFrom(
      backgroundColor: colors.surface,
      side: BorderSide(color: colors.primary, width: 1.2),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Title(
          icon: Icons.check_rounded,
          text: 'Sugestão da IA aplicada',
        ),
        const SizedBox(height: 8),
        _Body(reason),
        const SizedBox(height: 14),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: OutlinedButton(
                style: buttonStyle,
                onPressed: onUndo,
                child: const Text('Desfazer', textAlign: TextAlign.center),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                style: buttonStyle,
                onPressed: canSuggest ? onSuggest : null,
                child: const Text(
                  'Sugerir de novo',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
