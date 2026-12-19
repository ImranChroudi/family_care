import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/widgets/placeholder_page.dart';
import 'package:material_ui/material_ui.dart';

class HealthRecordsPage extends StatelessWidget {
  const HealthRecordsPage({super.key});

  static const Key pageKey = Key('health_records_page');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderPage(
      key: pageKey,
      title: l10n.navHealthRecords,
      message: l10n.placeholderMessage,
    );
  }
}
