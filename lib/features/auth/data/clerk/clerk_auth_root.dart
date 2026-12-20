import 'package:app_medicament/features/auth/data/clerk/clerk_auth_runtime.dart';
import 'package:flutter/widgets.dart';

/// Root widget that provides Clerk auth state below it. It is intentionally
/// the only bridge from the data layer into the app widget tree.
class ClerkAuthRoot extends StatelessWidget {
  const ClerkAuthRoot({super.key, required this.runtime, required this.child});

  final ClerkAuthRuntime runtime;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return runtime.buildAuthRoot(child: child);
  }
}
