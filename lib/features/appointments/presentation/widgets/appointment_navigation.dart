import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Pushes the Add appointment form and confirms a successful save.
Future<void> openAddAppointmentPage(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final added = await context.push<bool>(AppRoutes.appointmentNew);
  if (added == true && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.appointmentAdded)));
  }
}
