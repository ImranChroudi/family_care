import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_status_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Medication, task, and appointment statuses from docs/UI_GUIDE.md.
/// Every status has an icon, a label, and a color.
enum AppStatus {
  taken,
  done,
  completed,
  pending,
  scheduled,
  open,
  needsAttention,
  notConfirmed,
  cancelled,
  paused,
  ended,
  active,
}

extension AppStatusX on AppStatus {
  String label(AppLocalizations l10n) => switch (this) {
    AppStatus.taken => l10n.statusTaken,
    AppStatus.done => l10n.statusDone,
    AppStatus.completed => l10n.statusCompleted,
    AppStatus.pending => l10n.statusPending,
    AppStatus.scheduled => l10n.statusScheduled,
    AppStatus.open => l10n.statusOpen,
    AppStatus.needsAttention => l10n.statusNeedsAttention,
    AppStatus.notConfirmed => l10n.statusNotConfirmed,
    AppStatus.cancelled => l10n.statusCancelled,
    AppStatus.paused => l10n.statusPaused,
    AppStatus.ended => l10n.statusEnded,
    AppStatus.active => l10n.statusActive,
  };

  IconData get icon => switch (this) {
    AppStatus.taken ||
    AppStatus.done ||
    AppStatus.completed ||
    AppStatus.active => Icons.check_circle,
    AppStatus.pending || AppStatus.scheduled => Icons.schedule,
    AppStatus.open => Icons.radio_button_unchecked,
    AppStatus.needsAttention => Icons.warning_amber_rounded,
    AppStatus.notConfirmed => Icons.help_outline,
    AppStatus.cancelled || AppStatus.ended => Icons.cancel_outlined,
    AppStatus.paused => Icons.pause_circle_outline,
  };

  Color color(AppStatusColors colors) => switch (this) {
    AppStatus.taken ||
    AppStatus.done ||
    AppStatus.completed ||
    AppStatus.active => colors.taken,
    AppStatus.pending ||
    AppStatus.scheduled ||
    AppStatus.open => colors.pending,
    AppStatus.needsAttention => colors.needsAttention,
    AppStatus.notConfirmed => colors.unconfirmed,
    AppStatus.cancelled ||
    AppStatus.paused ||
    AppStatus.ended => colors.inactive,
  };
}
