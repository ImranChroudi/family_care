import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_destinations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/email_verification_banner.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Responsive shell: bottom navigation under 900 dp, sidebar from 900 dp.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const double wideBreakpoint = 900;
  static const double maxContentWidth = 1100;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= wideBreakpoint;
    final currentIndex = navigationShell.currentIndex;
    final currentDestination = AppDestination.values[currentIndex];

    return Scaffold(
      appBar: AppBar(title: Text(currentDestination.label(l10n))),
      body: Column(
        children: [
          const EmailVerificationBanner(),
          Expanded(
            child: isWide
                ? _WideLayout(
                    navigationShell: navigationShell,
                    currentIndex: currentIndex,
                    horizontalPadding: tokens.spacing.xl,
                  )
                : navigationShell,
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: currentIndex < mobileDestinations.length
                  ? currentIndex
                  : 0,
              onDestinationSelected: (index) => _goBranch(index),
              destinations: [
                for (final destination in mobileDestinations)
                  NavigationDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
                    label: destination.label(l10n),
                    tooltip: destination.label(l10n),
                  ),
              ],
            ),
    );
  }

  void _goBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

class _WideLayout extends StatelessWidget {
  const _WideLayout({
    required this.navigationShell,
    required this.currentIndex,
    required this.horizontalPadding,
  });

  final StatefulNavigationShell navigationShell;
  final int currentIndex;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        NavigationRail(
          extended: true,
          selectedIndex: currentIndex,
          onDestinationSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: [
            for (final destination in AppDestination.values)
              NavigationRailDestination(
                icon: Icon(destination.icon),
                selectedIcon: Icon(destination.selectedIcon),
                label: Text(destination.label(l10n)),
              ),
          ],
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppShell.maxContentWidth,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: navigationShell,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
