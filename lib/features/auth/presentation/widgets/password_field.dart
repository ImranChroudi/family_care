import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// Password input with a localized show/hide visibility toggle.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.errorText,
    this.onBlur,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.autofillHints,
  });

  final TextEditingController controller;
  final String? errorText;
  final VoidCallback? onBlur;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = AppThemeExtension.of(context);

    return AuthTextField(
      controller: widget.controller,
      label: l10n.passwordLabel,
      errorText: widget.errorText,
      onBlur: widget.onBlur,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      obscureText: _obscured,
      suffixIcon: IconButton(
        tooltip: _obscured ? l10n.showPassword : l10n.hidePassword,
        onPressed: () => setState(() => _obscured = !_obscured),
        icon: Icon(
          _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: tokens.iconStandard,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        constraints: BoxConstraints(
          minWidth: tokens.minTapTarget,
          minHeight: tokens.minTapTarget,
        ),
      ),
    );
  }
}
