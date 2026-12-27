import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record.dart';
import 'package:material_ui/material_ui.dart';

/// Card for one health record in the Health records list.
class HealthRecordTile extends StatelessWidget {
  const HealthRecordTile({super.key, required this.record, this.onTap});

  final HealthRecord record;
  final VoidCallback? onTap;

  static Key tileKey(String recordId) => ValueKey('health_record_$recordId');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final material = MaterialLocalizations.of(context);
    final file = record.primaryFile;
    final displayDate = record.recordDate ?? record.createdAt;
    final formattedDate = displayDate == null
        ? null
        : material.formatMediumDate(displayDate.toLocal());
    final showFileName = file != null && file.originalName != record.title;

    final content = Padding(
      padding: EdgeInsets.all(tokens.spacing.lg),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              file != null && file.isImage
                  ? Icons.image_outlined
                  : Icons.picture_as_pdf_outlined,
              size: tokens.iconStandard,
              color: theme.colorScheme.primary,
            ),
          ),
          SizedBox(width: tokens.spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(record.title, style: theme.textTheme.titleMedium),
                if (showFileName) ...[
                  SizedBox(height: tokens.spacing.xs),
                  Text(
                    file.originalName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (formattedDate != null) ...[
                  SizedBox(height: tokens.spacing.xs),
                  Text(
                    formattedDate,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onTap != null) ...[
            SizedBox(width: tokens.spacing.sm),
            ExcludeSemantics(
              child: Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );

    final card = Card(
      key: tileKey(record.id),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(tokens.cardRadius),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: tokens.minTapTarget),
                child: content,
              ),
            ),
    );

    if (onTap == null) {
      return card;
    }
    return Semantics(
      button: true,
      label: l10n.healthRecordsOpenAppointment(record.title),
      child: card,
    );
  }
}

