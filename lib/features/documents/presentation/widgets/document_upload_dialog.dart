import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/app_text_field.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record.dart';
import 'package:app_medicament/features/documents/domain/value_objects/health_record_draft.dart';
import 'package:app_medicament/features/documents/presentation/providers/health_record_providers.dart';
import 'package:app_medicament/features/documents/presentation/widgets/health_record_messages.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the document upload dialog and returns `true` when the upload succeeds.
Future<bool?> showDocumentUploadDialog(
  BuildContext context, {
  required String spaceId,
  required String recipientId,
  required String appointmentId,
  required String currentUid,
  required PickedHealthDocument document,
  DateTime? recordDate,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => DocumentUploadDialog(
      spaceId: spaceId,
      recipientId: recipientId,
      appointmentId: appointmentId,
      currentUid: currentUid,
      document: document,
      recordDate: recordDate,
    ),
  );
}

class DocumentUploadDialog extends ConsumerStatefulWidget {
  const DocumentUploadDialog({
    super.key,
    required this.spaceId,
    required this.recipientId,
    required this.appointmentId,
    required this.currentUid,
    required this.document,
    this.recordDate,
  });

  final String spaceId;
  final String recipientId;
  final String appointmentId;
  final String currentUid;
  final PickedHealthDocument document;
  final DateTime? recordDate;

  static const Key dialogKey = Key('document_upload_dialog');
  static const Key titleFieldKey = Key('document_upload_title_field');
  static const Key cancelButtonKey = Key('document_upload_cancel');
  static const Key submitButtonKey = Key('document_upload_submit');

  static Key categoryChipKey(HealthRecordCategory category) =>
      ValueKey('document_category_${category.wireValue}');

  @override
  ConsumerState<DocumentUploadDialog> createState() =>
      _DocumentUploadDialogState();
}

class _DocumentUploadDialogState extends ConsumerState<DocumentUploadDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final String _normalizedFileName;
  HealthRecordCategory _category = HealthRecordCategory.other;

  @override
  void initState() {
    super.initState();
    _normalizedFileName = HealthRecordRules.normalizeOriginalName(
      widget.document.originalName,
    );
    _titleController = TextEditingController(text: _normalizedFileName);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }

    final uploaded = await ref
        .read(healthDocumentUploadControllerProvider.notifier)
        .upload(
          spaceId: widget.spaceId,
          createdByUid: widget.currentUid,
          draft: HealthRecordDraft(
            recipientId: widget.recipientId,
            appointmentId: widget.appointmentId,
            title: _titleController.text.trim(),
            category: _category,
            recordDate: widget.recordDate,
          ),
          document: widget.document,
        );
    if (!mounted) {
      return;
    }
    if (uploaded) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final uploadState = ref.watch(healthDocumentUploadControllerProvider);
    final failureCode = uploadState.failureCode;

    return PopScope(
      canPop: !uploadState.isUploading,
      child: AlertDialog(
        key: DocumentUploadDialog.dialogKey,
        title: Text(l10n.healthDocumentUploadTitle),
        content: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SelectedFileSummary(
                    fileName: _normalizedFileName,
                    helperText: l10n.healthDocumentUploadHelper,
                  ),
                  SizedBox(height: tokens.spacing.lg),
                  AppTextField(
                    key: DocumentUploadDialog.titleFieldKey,
                    label: l10n.healthDocumentTitleLabel,
                    controller: _titleController,
                    enabled: !uploadState.isUploading,
                    textInputAction: TextInputAction.done,
                    validator: (value) {
                      final error = HealthRecordRules.validateTitle(value);
                      return error == null
                          ? null
                          : healthRecordTitleErrorMessage(l10n, error);
                    },
                    onFieldSubmitted: (_) => _submit(),
                  ),
                SizedBox(height: tokens.spacing.lg),
                Text(
                  l10n.healthDocumentCategoryLabel,
                  style: theme.textTheme.labelLarge,
                ),
                SizedBox(height: tokens.spacing.sm),
                Wrap(
                  spacing: tokens.spacing.sm,
                  runSpacing: tokens.spacing.sm,
                  children: [
                    for (final category in HealthRecordCategory.values)
                      ChoiceChip(
                        key: DocumentUploadDialog.categoryChipKey(category),
                        label: Text(healthRecordCategoryLabel(l10n, category)),
                        selected: _category == category,
                        onSelected: uploadState.isUploading
                            ? null
                            : (selected) {
                                if (selected) {
                                  setState(() => _category = category);
                                }
                              },
                      ),
                  ],
                ),
                if (failureCode != null) ...[
                  SizedBox(height: tokens.spacing.lg),
                  HealthRecordErrorBanner(
                    message: healthRecordFailureMessage(l10n, failureCode),
                  ),
                ],
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            key: DocumentUploadDialog.cancelButtonKey,
            onPressed: uploadState.isUploading
                ? null
                : () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: DocumentUploadDialog.submitButtonKey,
            onPressed: uploadState.isUploading ? null : _submit,
            child: uploadState.isUploading
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.colorScheme.onPrimary,
                          semanticsLabel: l10n.healthDocumentUploading,
                        ),
                      ),
                      SizedBox(width: tokens.spacing.sm),
                      Text(l10n.healthDocumentUploading),
                    ],
                  )
                : Text(l10n.healthDocumentUploadButton),
          ),
        ],
      ),
    );
  }
}

class _SelectedFileSummary extends StatelessWidget {
  const _SelectedFileSummary({
    required this.fileName,
    required this.helperText,
  });

  final String fileName;
  final String helperText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(tokens.inputRadius),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.healthDocumentSelectedFile,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: tokens.spacing.xs),
            Text(fileName, style: theme.textTheme.titleMedium),
            SizedBox(height: tokens.spacing.xs),
            Text(
              helperText,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
