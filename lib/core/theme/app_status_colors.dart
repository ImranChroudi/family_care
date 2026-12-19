import 'package:material_ui/material_ui.dart';

/// Status colors from docs/UI_GUIDE.md (section 2.1).
/// Each status must always be paired with an icon and a text label.
class AppStatusColors {
  const AppStatusColors({
    required this.taken,
    required this.pending,
    required this.needsAttention,
    required this.unconfirmed,
    required this.inactive,
  });

  final Color taken;
  final Color pending;
  final Color needsAttention;
  final Color unconfirmed;
  final Color inactive;

  static const AppStatusColors light = AppStatusColors(
    taken: Color(0xFF2E7D32),
    pending: Color(0xFF1F7A8C),
    needsAttention: Color(0xFFB26A00),
    unconfirmed: Color(0xFFC2410C),
    inactive: Color(0xFF6B7A80),
  );
}
