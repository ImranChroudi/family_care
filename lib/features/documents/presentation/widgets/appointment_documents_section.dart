import 'dart:async';

import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record.dart';
import 'package:app_medicament/features/documents/domain/repositories/document_file_picker.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_record_repository.dart';
import 'package:app_medicament/features/documents/domain/value_objects/health_record_draft.dart';
import 'package:app_medicament/features/documents/presentation/providers/health_record_providers.dart';
import 'package:app_medicament/features/documents/presentation/widgets/document_image_preview_dialog.dart';
import 'package:app_medicament/features/documents/presentation/widgets/document_upload_dialog.dart';
import 'package:app_medicament/features/documents/presentation/widgets/health_record_messages.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// "Related documents" section shown on a completed appointment.
class AppointmentDocumentsSection extends ConsumerStatefulWidget {
  const AppointmentDocumentsSection({
    super.key,
    required this.spaceId,
    required this.recipientId,
    required this.appointmentId,
    required this.currentUid,
    this.recordDate,
  });

  final String spaceId;
  final String recipientId;
  final String appointmentId;
  final String currentUid;
  final DateTime? recordDate;

  static const Key sectionKey = Key('appointment_documents_section');
  static const Key addDocumentButtonKey = Key('appointment_add_document');
  static const Key removeConfirmKey = Key('document_remove_confirm');
  static const Key removeCancelKey = Key('document_remove_cancel');

  static Key viewButtonKey(String recordId) =>
      ValueKey('document_view_$recordId');
  static Key downloadButtonKey(String recordId) =>
      ValueKey('document_download_$recordId');
  static Key removeButtonKey(String recordId) =>
      ValueKey('document_remove_$recordId');

  @override
  ConsumerState<AppointmentDocumentsSection> createState() =>
      _AppointmentDocumentsSectionState();
}

class _AppointmentDocumentsSectionState
    extends ConsumerState<AppointmentDocumentsSection> {
  bool _isPicking = false;
  HealthRecordFailureCode? _pickFailure;

  Future<void> _addDocument() async {
    if (_isPicking) {
      return;
    }
    setState(() {
      _isPicking = true;
      _pickFailure = null;
    });
    ref.read(healthDocumentActionsControllerProvider.notifier).clearFailure();
    ref.read(healthRecordDeleteControllerProvider.notifier).clearFailure();

    final picked = await ref.read(documentFilePickerProvider).pickDocument();
    if (!mounted) {
      return;
    }
    setState(() => _isPicking = false);

    switch (picked) {
      case DocumentPickCancelled():
        return;
      case DocumentPickFailed(:final code):
        setState(() => _pickFailure = code);
        return;
      case DocumentPicked(:final document):
        if (HealthRecordRules.validateDocument(document) != null) {
          setState(() => _pickFailure = HealthRecordFailureCode.invalidFile);
          return;
        }
        final uploaded = await showDocumentUploadDialog(
          context,
          spaceId: widget.spaceId,
          recipientId: widget.recipientId,
          appointmentId: widget.appointmentId,
          currentUid: widget.currentUid,
          document: document,
          recordDate: widget.recordDate,
        );
        if (!mounted || uploaded != true) {
          return;
        }
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.healthDocumentUploaded)));
    }
  }

  Future<void> _viewRecord(HealthRecord record) async {
    setState(() => _pickFailure = null);
    final preview = await ref
        .read(healthDocumentActionsControllerProvider.notifier)
        .openRecord(record);
    if (!mounted || preview == null) {
      return;
    }
    await showDocumentImagePreviewDialog(context, preview: preview);
  }

  Future<void> _downloadRecord(HealthRecord record) async {
    setState(() => _pickFailure = null);
    final saved = await ref
        .read(healthDocumentActionsControllerProvider.notifier)
        .saveRecord(record);
    if (!mounted || !saved) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.healthDocumentDownloaded)));
  }

  Future<void> _removeRecord(HealthRecord record) async {
    setState(() => _pickFailure = null);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.healthDocumentRemoveTitle),
        content: Text(l10n.healthDocumentRemoveMessage(record.title)),
        actions: [
          TextButton(
            key: AppointmentDocumentsSection.removeCancelKey,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: AppointmentDocumentsSection.removeConfirmKey,
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.healthDocumentRemoveConfirm),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) {
      return;
    }
    final removed = await ref
        .read(healthRecordDeleteControllerProvider.notifier)
        .deleteRecord(spaceId: widget.spaceId, record: record);
    if (!mounted || !removed) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.healthDocumentRemoved)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final query = (
      spaceId: widget.spaceId,
      appointmentId: widget.appointmentId,
    );
    final recordsAsync = ref.watch(appointmentDocumentsProvider(query));
    final actionsState = ref.watch(healthDocumentActionsControllerProvider);
    final deleteState = ref.watch(healthRecordDeleteControllerProvider);
    final activeFailure =
        _pickFailure ?? actionsState.failureCode ?? deleteState.failureCode;

    return Column(
      key: AppointmentDocumentsSection.sectionKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: tokens.spacing.sm,
          runSpacing: tokens.spacing.sm,
          children: [
            Text(l10n.healthDocumentsTitle, style: theme.textTheme.titleMedium),
            OutlinedButton.icon(
              key: AppointmentDocumentsSection.addDocumentButtonKey,
              onPressed: _isPicking ? null : () => unawaited(_addDocument()),
              style: OutlinedButton.styleFrom(
                minimumSize: Size(tokens.minTapTarget, tokens.minTapTarget),
              ),
              icon: const Icon(Icons.upload_file_outlined),
              label: Text(l10n.healthDocumentsAdd),
            ),
          ],
        ),
        SizedBox(height: tokens.spacing.md),
        if (activeFailure == HealthRecordFailureCode.unavailable) ...[
          const OfflineBanner(),
          SizedBox(height: tokens.spacing.sm),
        ],
        if (activeFailure != null) ...[
          HealthRecordErrorBanner(
            message: healthRecordFailureMessage(l10n, activeFailure),
          ),
          SizedBox(height: tokens.spacing.md),
        ],
        recordsAsync.when(
          loading: () => const _DocumentsLoading(),
          error: (_, _) => ErrorState(
            message: l10n.healthDocumentsLoadError,
            onRetry: () =>
                ref.invalidate(healthRecordsProvider(widget.spaceId)),
          ),
          data: (result) => switch (result) {
            HealthRecordsFailed(:final code) => _DocumentsLoadFailure(
              code: code,
              onRetry: () =>
                  ref.invalidate(healthRecordsProvider(widget.spaceId)),
            ),
            HealthRecordsLoaded(:final records) =>
              records.isEmpty
                  ? Card(
                      child: Padding(
                        padding: EdgeInsets.all(tokens.spacing.lg),
                        child: Text(
                          l10n.healthDocumentsEmpty,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final record in records) ...[
                          _AppointmentDocumentCard(
                            record: record,
                            isViewing: actionsState.isBusyWith(
                              record.id,
                              HealthDocumentActionKind.open,
                            ),
                            isDownloading: actionsState.isBusyWith(
                              record.id,
                              HealthDocumentActionKind.save,
                            ),
                            isRemoving: deleteState.isDeleting(record.id),
                            isBusy:
                                actionsState.isBusy(record.id) ||
                                deleteState.isDeleting(record.id),
                            onView: () => unawaited(_viewRecord(record)),
                            onDownload: () =>
                                unawaited(_downloadRecord(record)),
                            onRemove: () => unawaited(_removeRecord(record)),
                          ),
                          SizedBox(height: tokens.spacing.md),
                        ],
                      ],
                    ),
          },
        ),
      ],
    );
  }
}

class _AppointmentDocumentCard extends StatelessWidget {
  const _AppointmentDocumentCard({
    required this.record,
    required this.isViewing,
    required this.isDownloading,
    required this.isRemoving,
    required this.isBusy,
    required this.onView,
    required this.onDownload,
    required this.onRemove,
  });

  final HealthRecord record;
  final bool isViewing;
  final bool isDownloading;
  final bool isRemoving;
  final bool isBusy;
  final VoidCallback onView;
  final VoidCallback onDownload;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final file = record.primaryFile;
    final categoryLabel = healthRecordCategoryLabel(l10n, record.category);
    final showFileName = file != null && file.originalName != record.title;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                      SizedBox(height: tokens.spacing.xs),
                      Text(
                        categoryLabel,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (showFileName) ...[
                        SizedBox(height: tokens.spacing.xs),
                        Text(
                          file.originalName,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.sm),
            Wrap(
              spacing: tokens.spacing.sm,
              runSpacing: tokens.spacing.sm,
              children: [
                _DocumentActionButton(
                  buttonKey: AppointmentDocumentsSection.viewButtonKey(
                    record.id,
                  ),
                  icon: Icons.visibility_outlined,
                  tooltip: l10n.healthDocumentViewTooltip(record.title),
                  isLoading: isViewing,
                  onPressed: isBusy ? null : onView,
                ),
                _DocumentActionButton(
                  buttonKey: AppointmentDocumentsSection.downloadButtonKey(
                    record.id,
                  ),
                  icon: Icons.download_outlined,
                  tooltip: l10n.healthDocumentDownloadTooltip(record.title),
                  isLoading: isDownloading,
                  onPressed: isBusy ? null : onDownload,
                ),
                _DocumentActionButton(
                  buttonKey: AppointmentDocumentsSection.removeButtonKey(
                    record.id,
                  ),
                  icon: Icons.delete_outline,
                  color: theme.colorScheme.error,
                  tooltip: l10n.healthDocumentRemoveTooltip(record.title),
                  isLoading: isRemoving,
                  onPressed: isBusy ? null : onRemove,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentActionButton extends StatelessWidget {
  const _DocumentActionButton({
    required this.buttonKey,
    required this.icon,
    required this.tooltip,
    required this.isLoading,
    required this.onPressed,
    this.color,
  });

  final Key buttonKey;
  final IconData icon;
  final String tooltip;
  final bool isLoading;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    return IconButton(
      key: buttonKey,
      tooltip: tooltip,
      onPressed: onPressed,
      constraints: BoxConstraints(
        minWidth: tokens.minTapTarget,
        minHeight: tokens.minTapTarget,
      ),
      icon: isLoading
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: color,
                semanticsLabel: tooltip,
              ),
            )
          : Icon(icon, color: color),
    );
  }
}

class _DocumentsLoadFailure extends StatelessWidget {
  const _DocumentsLoadFailure({required this.code, required this.onRetry});

  final HealthRecordFailureCode code;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (code == HealthRecordFailureCode.unavailable) ...[
          const OfflineBanner(),
          SizedBox(height: tokens.spacing.sm),
        ],
        ErrorState(message: l10n.healthDocumentsLoadError, onRetry: onRetry),
      ],
    );
  }
}

class _DocumentsLoading extends StatelessWidget {
  const _DocumentsLoading();

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LoadingSkeleton(height: 112, borderRadius: tokens.cardRadius),
        SizedBox(height: tokens.spacing.md),
        LoadingSkeleton(height: 112, borderRadius: tokens.cardRadius),
      ],
    );
  }
}
