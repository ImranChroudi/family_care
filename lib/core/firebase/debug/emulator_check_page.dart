import 'package:app_medicament/core/firebase/debug/emulator_check_controller.dart';
import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// TEMPORARY Task 3a debug screen proving the app can reach all four
/// emulators. It is only registered in debug builds.
class EmulatorCheckPage extends ConsumerWidget {
  const EmulatorCheckPage({super.key});

  static const Key pageKey = Key('emulator_check_page');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final state = ref.watch(emulatorCheckControllerProvider);

    return Scaffold(
      key: pageKey,
      appBar: AppBar(title: Text(l10n.emulatorCheckTitle)),
      body: ListView(
        padding: EdgeInsets.all(tokens.spacing.lg),
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.md),
              child: Text(
                l10n.emulatorCheckWarning,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
          SizedBox(height: tokens.spacing.md),
          Text(
            l10n.emulatorCheckDescription,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          SizedBox(height: tokens.spacing.lg),
          _EmulatorCheckStep(label: l10n.emulatorCheckAuth, status: state.auth),
          _EmulatorCheckStep(
            label: l10n.emulatorCheckFirestore,
            status: state.firestore,
          ),
          _EmulatorCheckStep(
            label: l10n.emulatorCheckFunctions,
            status: state.functions,
          ),
          _EmulatorCheckStep(
            label: l10n.emulatorCheckStorage,
            status: state.storage,
          ),
          SizedBox(height: tokens.spacing.lg),
          FilledButton.icon(
            onPressed: state.isRunning
                ? null
                : () =>
                      ref.read(emulatorCheckControllerProvider.notifier).run(),
            icon: const Icon(Icons.play_arrow),
            label: Text(l10n.emulatorCheckRun),
          ),
        ],
      ),
    );
  }
}

class _EmulatorCheckStep extends StatelessWidget {
  const _EmulatorCheckStep({required this.label, required this.status});

  final String label;
  final EmulatorCheckStepStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    final (icon, statusLabel) = switch (status) {
      EmulatorCheckStepStatus.idle => (
        Icon(Icons.radio_button_unchecked, color: theme.colorScheme.outline),
        l10n.emulatorCheckNotStarted,
      ),
      EmulatorCheckStepStatus.running => (
        const SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        l10n.emulatorCheckRunning,
      ),
      EmulatorCheckStepStatus.passed => (
        Icon(Icons.check_circle_outline, color: theme.colorScheme.primary),
        l10n.emulatorCheckPassed,
      ),
      EmulatorCheckStepStatus.failed => (
        Icon(Icons.error_outline, color: theme.colorScheme.error),
        l10n.emulatorCheckFailed,
      ),
    };

    return Card(
      margin: EdgeInsets.only(bottom: tokens.spacing.sm),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.md),
        child: Row(
          children: [
            ExcludeSemantics(child: icon),
            SizedBox(width: tokens.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.bodyLarge),
                  SizedBox(height: tokens.spacing.xs),
                  Text(statusLabel, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
