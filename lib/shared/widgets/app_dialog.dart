import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Dialog de confirmação do app, com espaço livre para qualquer conteúdo.
///
/// [onConfirm] retorna `null` se deu certo, e o dialog fecha, ou a mensagem de
/// erro, que aparece no próprio dialog. Enquanto executa, o dialog fica
/// bloqueado e o botão mostra o carregamento.
///
/// ```dart
/// final confirmed = await AppDialog.show(
///   context,
///   title: 'Excluir dívida',
///   message: 'Essa ação não pode ser desfeita.',
///   confirmLabel: 'Excluir',
///   onConfirm: controller.delete,
/// );
/// ```
class AppDialog extends StatefulWidget {
  const AppDialog({
    super.key,
    required this.title,
    required this.onConfirm,
    this.message,
    this.confirmLabel = 'Confirmar',
    this.cancelLabel = 'Cancelar',
    this.child,
  });

  final String title;
  final String? message;
  final String confirmLabel;
  final String cancelLabel;
  final Future<String?> Function() onConfirm;
  final Widget? child;

  /// Abre o dialog. Retorna `true` só se a ação foi confirmada com sucesso.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required Future<String?> Function() onConfirm,
    String? message,
    String confirmLabel = 'Confirmar',
    String cancelLabel = 'Cancelar',
    Widget? child,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AppDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        onConfirm: onConfirm,
        child: child,
      ),
    );
    return confirmed ?? false;
  }

  @override
  State<AppDialog> createState() => _AppDialogState();
}

class _AppDialogState extends State<AppDialog> {
  bool _isSubmitting = false;
  String? _errorMessage;

  Future<void> _confirm() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final errorMessage = await widget.onConfirm();
    if (!mounted) return;

    if (errorMessage == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _isSubmitting = false;
      _errorMessage = errorMessage;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final message = widget.message;
    final child = widget.child;
    final errorMessage = _errorMessage;

    return PopScope(
      canPop: !_isSubmitting,
      child: Dialog(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.border),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            widget.title,
                            style: textTheme.titleLarge?.copyWith(
                              color: colors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (message != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            message,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                        if (child != null) ...[
                          const SizedBox(height: 16),
                          AbsorbPointer(absorbing: _isSubmitting, child: child),
                        ],
                        if (errorMessage != null) ...[
                          const SizedBox(height: 12),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              errorMessage,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => Navigator.of(context).pop(false),
                        child: Text(
                          widget.cancelLabel,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    Expanded(
                      child: FilledButton(
                        onPressed: _isSubmitting ? null : _confirm,
                        child: _isSubmitting
                            ? SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colors.textSecondary,
                                  semanticsLabel: 'Carregando',
                                ),
                              )
                            : Text(
                                widget.confirmLabel,
                                textAlign: TextAlign.center,
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
