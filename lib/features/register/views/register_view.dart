import 'dart:math';

import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/register/controllers/register_controller.dart';
import 'package:cleanstack/features/register/views/widgets/ai_suggestion_card.dart';
import 'package:cleanstack/features/register/views/widgets/rating_selector.dart';
import 'package:cleanstack/features/register/views/widgets/references_field.dart';
import 'package:cleanstack/features/register/views/widgets/score_card.dart';
import 'package:cleanstack/features/register/views/widgets/score_footer.dart';
import 'package:cleanstack/features/register/views/widgets/status_selector.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/widgets/app_dialog.dart';
import 'package:cleanstack/shared/widgets/app_nav_bar.dart';
import 'package:cleanstack/shared/widgets/app_select.dart';
import 'package:cleanstack/shared/widgets/app_text_field.dart';
import 'package:cleanstack/shared/widgets/app_top_bar.dart';
import 'package:cleanstack/shared/widgets/form_label.dart';
import 'package:cleanstack/shared/widgets/page_title.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

typedef _RatingTexts = Map<DebtRating, ({String label, String scale})>;

/// Formulário de dívida, para cadastro e edição. Ao salvar, fecha devolvendo
/// a [DebtModel] salva.
class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  static String route = '/register';

  static const double _maxContentWidth = 720;

  static const _RatingTexts _ratings = {
    DebtRating.impact: (label: 'Impacto', scale: '1 pouco · 5 muito'),
    DebtRating.risk: (label: 'Risco', scale: '1 improvável · 5 iminente'),
    DebtRating.effort: (label: 'Esforço', scale: '1 horas · 5 semanas'),
  };

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RegisterController>();
    final isWide = AppLayout.isWide(context);

    return PopScope<Object?>(
      canPop: !controller.isSaving && !controller.hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave(context, controller);
      },
      child: Scaffold(
        appBar: isWide
            ? const AppNavBar()
            : AppTopBar(
                title: controller.isEditing ? 'Editar dívida' : 'Nova dívida',
              ),
        bottomNavigationBar: isWide
            ? null
            : ScoreFooter(
                score: controller.score,
                isSaving: controller.isSaving,
                maxContentWidth: _maxContentWidth,
                onSave: controller.canSave
                    ? () => _save(context, controller)
                    : null,
              ),
        body: SafeArea(
          top: false,
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final gutter = isWide
                  ? max(
                      32.0,
                      (constraints.maxWidth - AppLayout.wideMaxContentWidth) /
                          2,
                    )
                  : max(16.0, (constraints.maxWidth - _maxContentWidth) / 2);

              return SingleChildScrollView(
                controller: controller.scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: isWide
                    ? EdgeInsets.fromLTRB(gutter, 20, gutter, 40)
                    : EdgeInsets.fromLTRB(gutter, 16, gutter, 28),
                child: AbsorbPointer(
                  absorbing: controller.isSaving,
                  child: isWide
                      ? _WideForm(
                          controller: controller,
                          ratings: _ratings,
                          onSave: () => _save(context, controller),
                        )
                      : _Form(controller: controller, ratings: _ratings),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _save(
    BuildContext context,
    RegisterController controller,
  ) async {
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    final saved = await controller.save();
    if (!context.mounted) return;

    if (saved != null) {
      Navigator.of(context).pop(saved);
      return;
    }

    final errorMessage = controller.errorMessage;
    if (errorMessage != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(errorMessage)));
      return;
    }

    // Os campos obrigatórios ficam no topo do formulário.
    if (controller.errorOf('title') != null) {
      controller.titleFocus.requestFocus();
    }
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      controller.scrollController.jumpTo(0);
    } else {
      await controller.scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _confirmLeave(
    BuildContext context,
    RegisterController controller,
  ) async {
    if (controller.isSaving) return;
    final discard = await AppDialog.show(
      context,
      title: 'Descartar alterações?',
      message: 'O que você preencheu não será salvo.',
      confirmLabel: 'Descartar',
      cancelLabel: 'Continuar',
      onConfirm: () async => null,
    );
    if (discard && context.mounted) Navigator.of(context).pop();
  }
}

/// Celular: uma coluna, com a classificação depois das informações.
class _Form extends StatelessWidget {
  const _Form({required this.controller, required this.ratings});

  final RegisterController controller;
  final _RatingTexts ratings;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoFields(controller: controller),
        const SizedBox(height: 24),
        Divider(height: 1, thickness: 1, color: colors.border),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(
            'Classificação',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _ClassificationFields(controller: controller, ratings: ratings),
      ],
    );
  }
}

/// Telas largas: informações à esquerda; classificação, prioridade e botões
/// à direita, como no mockup.
class _WideForm extends StatelessWidget {
  const _WideForm({
    required this.controller,
    required this.ratings,
    required this.onSave,
  });

  final RegisterController controller;
  final _RatingTexts ratings;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          // maybePop respeita o aviso de descartar alterações.
          onPressed: () => Navigator.maybePop(context),
          style: TextButton.styleFrom(
            foregroundColor: colors.textSecondary,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 36),
            textStyle: textTheme.bodyMedium?.copyWith(
              decoration: TextDecoration.underline,
            ),
          ),
          icon: const Icon(Icons.arrow_back_rounded, size: 16),
          label: const Text('Voltar para a lista'),
        ),
        const SizedBox(height: 12),
        PageTitle(
          title: controller.isEditing
              ? 'Editar dívida técnica'
              : 'Nova dívida técnica',
          subtitle:
              'Registre a pendência e classifique. A prioridade é calculada '
              'na hora.',
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: _Panel(
                title: '1. Informações',
                child: _InfoFields(controller: controller),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Panel(
                    title: '2. Classificação',
                    child: _ClassificationFields(
                      controller: controller,
                      ratings: ratings,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ScoreCard(score: controller.score),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 10,
                    children: [
                      OutlinedButton(
                        onPressed: controller.isSaving
                            ? null
                            : () => Navigator.maybePop(context),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: colors.border),
                          minimumSize: const Size(110, 48),
                        ),
                        child: const Text('Cancelar'),
                      ),
                      FilledButton(
                        onPressed: controller.canSave && !controller.isSaving
                            ? onSave
                            : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(150, 48),
                        ),
                        child: controller.isSaving
                            ? SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: colors.textSecondary,
                                  semanticsLabel: 'Salvando',
                                ),
                              )
                            : Text(
                                controller.isEditing
                                    ? 'Salvar alterações'
                                    : 'Salvar dívida',
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Card de uma etapa do formulário largo.
class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// Título, descrição, seleções, status e links.
class _InfoFields extends StatelessWidget {
  const _InfoFields({required this.controller});

  final RegisterController controller;

  @override
  Widget build(BuildContext context) {
    final foundIn = AppSelect<String>(
      label: 'Onde foi achada',
      value: controller.foundIn,
      items: controller.foundInOptions,
      itemLabel: (origin) => origin,
      emptyLabel: 'Não informado',
      onChanged: controller.selectFoundIn,
    );
    final status = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FormLabel('Status'),
        StatusSelector(
          value: controller.status,
          onChanged: controller.selectStatus,
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Título',
          controller: controller.titleController,
          focusNode: controller.titleFocus,
          hint: 'Ex.: Biblioteca de autenticação desatualizada',
          errorText: controller.errorOf('title'),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Descrição',
          controller: controller.descriptionController,
          hint: 'O que é e o que pode causar',
          minLines: 3,
          maxLines: 8,
          keyboardType: TextInputType.multiline,
        ),
        const SizedBox(height: 16),
        _Pair(
          first: AppSelect<String>(
            label: 'Sistema',
            value: controller.system,
            items: controller.systemOptions,
            itemLabel: (system) => system,
            errorText: controller.errorOf('system'),
            onChanged: controller.selectSystem,
          ),
          second: AppTextField(
            label: 'Componente',
            controller: controller.componentController,
            hint: 'Ex.: auth',
            textInputAction: TextInputAction.done,
          ),
        ),
        const SizedBox(height: 16),
        _Pair(
          first: AppSelect<String>(
            label: 'Tipo',
            value: controller.type,
            items: controller.typeOptions,
            itemLabel: (type) => type,
            errorText: controller.errorOf('type'),
            onChanged: controller.selectType,
          ),
          second: AppSelect<String>(
            label: 'Responsável',
            value: controller.assignee?.name,
            items: [for (final a in controller.assigneeOptions) a.name],
            itemLabel: (name) => name,
            emptyLabel: 'Ninguém',
            onChanged: controller.selectAssignee,
          ),
        ),
        const SizedBox(height: 16),
        // Os três botões de status precisam da linha inteira para o texto.
        status,
        const SizedBox(height: 16),
        foundIn,
        const SizedBox(height: 16),
        ReferencesField(
          inputs: controller.references,
          count: controller.referenceCount,
          onAdd: controller.addReference,
          onRemove: controller.removeReference,
        ),
      ],
    );
  }
}

/// Card da IA e as três notas.
class _ClassificationFields extends StatelessWidget {
  const _ClassificationFields({
    required this.controller,
    required this.ratings,
  });

  final RegisterController controller;
  final _RatingTexts ratings;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AiSuggestionCard(
          state: controller.aiState,
          reason: controller.aiReason,
          hasInput: controller.hasSuggestionInput,
          canSuggest: controller.canSuggest,
          onSuggest: controller.suggestClassification,
          onUndo: controller.undoSuggestion,
        ),
        for (final MapEntry(key: rating, value: (:label, :scale))
            in ratings.entries) ...[
          const SizedBox(height: 16),
          RatingSelector(
            label: label,
            scale: scale,
            value: controller.ratingOf(rating),
            isFromAi: controller.isFromAi(rating),
            onChanged: (value) => controller.setRating(rating, value),
          ),
        ],
      ],
    );
  }
}

/// Dois campos lado a lado. Em telas estreitas, um embaixo do outro.
class _Pair extends StatelessWidget {
  const _Pair({required this.first, required this.second});

  // Abaixo disso, cada campo ficaria estreito demais para o texto.
  static const double _minFieldWidth = 140;

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth < (_minFieldWidth * 2 + 12) * scale) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, const SizedBox(height: 16), second],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(child: first),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}
