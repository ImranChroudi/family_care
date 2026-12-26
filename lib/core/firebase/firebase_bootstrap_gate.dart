import 'package:app_medicament/app.dart';
import 'package:app_medicament/core/config/app_config.dart';
import 'package:app_medicament/core/firebase/firebase_bootstrap.dart';
import 'package:app_medicament/core/firebase/firebase_startup_result.dart';
import 'package:app_medicament/core/firebase/startup_error_screen.dart';
import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Initializes Firebase before showing the app and renders loading or startup
/// error states while doing so.
class FirebaseBootstrapGate extends StatefulWidget {
  const FirebaseBootstrapGate({
    super.key,
    this.config = AppConfig.fromEnvironment,
  });

  final AppConfig config;

  @override
  State<FirebaseBootstrapGate> createState() => _FirebaseBootstrapGateState();
}

class _FirebaseBootstrapGateState extends State<FirebaseBootstrapGate> {
  late Future<FirebaseStartupResult> _startup;

  @override
  void initState() {
    super.initState();
    _startup = FirebaseBootstrap.initialize(widget.config);
  }

  void _retry() {
    setState(() {
      _startup = FirebaseBootstrap.initialize(widget.config);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FirebaseStartupResult>(
      future: _startup,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _localizedApp(const _StartupLoading());
        }

        final result = snapshot.data;
        if (result is FirebaseStartupFailure) {
          return _localizedApp(
            StartupErrorScreen(kind: result.kind, onRetry: _retry),
          );
        }
        if (result is FirebaseStartupReady) {
          return const FamilyCareApp();
        }
        return _localizedApp(
          StartupErrorScreen(
            kind: FirebaseStartupFailureKind.initializationFailed,
            onRetry: _retry,
          ),
        );
      },
    );
  }

  Widget _localizedApp(Widget home) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SafeArea(child: home)),
    );
  }
}

class _StartupLoading extends StatelessWidget {
  const _StartupLoading();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: l10n.loading,
            child: const CircularProgressIndicator(),
          ),
          SizedBox(height: tokens.spacing.lg),
          Text(l10n.loading, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
