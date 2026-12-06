import 'package:material_ui/material_ui.dart';

import '../error/app_exception.dart';

/// Message centré (état vide, erreur…) avec action facultative.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  /// Erreur applicative, avec bouton « Réessayer » si pertinent.
  factory MessageView.error(AppException error, {VoidCallback? onRetry}) {
    final (icon, title) = switch (error) {
      NetworkException() => (Icons.wifi_off_rounded, 'Hors connexion'),
      QuotaExceededException() => (
        Icons.hourglass_empty_rounded,
        'Quota atteint',
      ),
      NotFoundException() => (Icons.search_off_rounded, 'Introuvable'),
      InvalidRequestException() => (
        Icons.info_outline_rounded,
        'Recherche impossible',
      ),
      _ => (Icons.error_outline_rounded, 'Erreur'),
    };
    final retry = error.isRetryable ? onRetry : null;
    return MessageView(
      icon: icon,
      title: title,
      message: error.message,
      actionLabel: retry == null ? null : 'Réessayer',
      onAction: retry,
    );
  }

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: .min,
          children: [
            Icon(icon, size: 48, color: muted),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleMedium, textAlign: .center),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                textAlign: .center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
