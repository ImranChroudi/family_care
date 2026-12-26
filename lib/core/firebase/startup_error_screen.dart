import 'package:app_medicament/core/firebase/firebase_startup_result.dart';
import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:material_ui/material_ui.dart';

/// Startup failure screen distinguishing missing configuration from a failed
/// Firebase initialization.
class StartupErrorScreen extends StatelessWidget {
  const StartupErrorScreen({
    super.key,
    required this.kind,
    required this.onRetry,
  });

  final FirebaseStartupFailureKind kind;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, message) = switch (kind) {
      FirebaseStartupFailureKind.notConfigured => (
        l10n.startupNotConfiguredTitle,
        l10n.startupNotConfiguredMessage,
      ),
      FirebaseStartupFailureKind.initializationFailed => (
        l10n.startupInitFailedTitle,
        l10n.startupInitFailedMessage,
      ),
    };

    return ErrorState(title: title, message: message, onRetry: onRetry);
  }
}
