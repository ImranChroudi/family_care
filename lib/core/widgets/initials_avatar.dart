import 'package:material_ui/material_ui.dart';

/// Initials avatar used for family members and caregivers.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 32,
    this.semanticLabel,
  });

  final String name;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avatar = SizedBox.square(
      dimension: size,
      child: CircleAvatar(
        backgroundColor: theme.colorScheme.primaryContainer,
        foregroundColor: theme.colorScheme.onPrimaryContainer,
        child: Text(
          _initials(name),
          style:
              (size >= 40
                      ? theme.textTheme.titleMedium
                      : theme.textTheme.labelLarge)
                  ?.copyWith(color: theme.colorScheme.onPrimaryContainer),
        ),
      ),
    );

    if (semanticLabel == null) {
      return ExcludeSemantics(child: avatar);
    }
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(child: avatar),
    );
  }

  String _initials(String value) {
    final parts = value
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}
