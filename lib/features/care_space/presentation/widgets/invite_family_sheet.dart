import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/invite_family_form.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the shared email-list invitation flow from the Family page.
Future<bool?> showInviteFamilySheet(
  BuildContext context, {
  required String spaceId,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: InviteFamilySheet(spaceId: spaceId),
    ),
  );
}

class InviteFamilySheet extends StatelessWidget {
  const InviteFamilySheet({super.key, required this.spaceId});

  final String spaceId;

  static const Key sheetKey = Key('invite_family_sheet');
  static const Key closeButtonKey = Key('invite_family_sheet_close');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return ConstrainedBox(
      key: sheetKey,
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.inviteFamilyTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  key: closeButtonKey,
                  tooltip: l10n.close,
                  onPressed: () => Navigator.of(context).pop(false),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.md),
            InviteFamilyForm(
              spaceId: spaceId,
              onCompleted: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}
