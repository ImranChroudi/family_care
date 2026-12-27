import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/features/documents/presentation/providers/health_record_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Displays an image document from in-memory bytes (never a download URL).
Future<void> showDocumentImagePreviewDialog(
  BuildContext context, {
  required HealthRecordImagePreview preview,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => DocumentImagePreviewDialog(preview: preview),
  );
}

class DocumentImagePreviewDialog extends StatelessWidget {
  const DocumentImagePreviewDialog({super.key, required this.preview});

  final HealthRecordImagePreview preview;

  static const Key dialogKey = Key('document_image_preview_dialog');
  static const Key closeButtonKey = Key('document_image_preview_close');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      key: dialogKey,
      title: Text(preview.record.title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 480),
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(tokens.inputRadius),
            child: Image.memory(
              preview.bytes,
              fit: BoxFit.contain,
              semanticLabel: l10n.healthDocumentPreviewSemantics(
                preview.file.originalName,
              ),
              errorBuilder: (context, error, stackTrace) {
                return Padding(
                  padding: EdgeInsets.all(tokens.spacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          Icons.broken_image_outlined,
                          size: tokens.iconLarge,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: tokens.spacing.sm),
                      Text(
                        l10n.healthDocumentNoPreview,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          key: closeButtonKey,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}
