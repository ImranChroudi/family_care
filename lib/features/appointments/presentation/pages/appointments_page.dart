import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/widgets/placeholder_page.dart';
import 'package:material_ui/material_ui.dart';

class AppointmentsPage extends StatelessWidget {
  const AppointmentsPage({super.key});

  static const Key pageKey = Key('appointments_page');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderPage(
      key: pageKey,
      title: l10n.navAppointments,
      message: l10n.placeholderMessage,
    );
  }
}
