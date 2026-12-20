import 'dart:async';

import 'package:app_medicament/app.dart';
import 'package:app_medicament/core/bootstrap/supabase_bootstrap.dart';
import 'package:app_medicament/core/config/app_config.dart';
import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/features/auth/data/clerk/clerk_auth_root.dart';
import 'package:app_medicament/features/auth/data/clerk/clerk_auth_runtime.dart';
import 'package:app_medicament/features/auth/data/repositories/clerk_auth_repository.dart';
import 'package:app_medicament/features/auth/domain/repositories/auth_repository.dart';
import 'package:app_medicament/features/auth/presentation/providers/auth_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class _BootstrapRuntime {
  const _BootstrapRuntime({required this.clerk, required this.repository});

  final ClerkAuthRuntime clerk;
  final AuthRepository repository;
}

/// Root widget that prepares Clerk and Supabase before building the app.
/// Shows loading and retryable error states instead of a blank screen when
/// configuration is missing or startup fails.
class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key, this.config = AppConfig.fromEnvironment});

  final AppConfig config;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  _BootstrapRuntime? _runtime;
  bool _isLoading = true;
  bool _isConfigurationError = false;
  int _attempt = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_initialize(++_attempt));
  }

  Future<_BootstrapRuntime> _createRuntime() async {
    final config = widget.config;
    if (!config.hasClerkConfig || !config.hasSupabaseConfig) {
      throw const _BootstrapConfigurationException();
    }
    final clerk = await ClerkAuthRuntime.initialize(
      publishableKey: config.clerkPublishableKey,
    );
    try {
      await initializeSupabase(config: config, accessToken: clerk.accessToken);
    } on Object {
      await clerk.dispose();
      rethrow;
    }
    return _BootstrapRuntime(
      clerk: clerk,
      repository: ClerkAuthRepository(runtime: clerk),
    );
  }

  Future<void> _initialize(int attempt) async {
    try {
      final runtime = await _createRuntime();
      if (!mounted || attempt != _attempt) {
        await runtime.clerk.dispose();
        return;
      }
      setState(() {
        _runtime = runtime;
        _isLoading = false;
      });
    } on _BootstrapConfigurationException {
      _showError(attempt, isConfigurationError: true);
    } on Object {
      _showError(attempt, isConfigurationError: false);
    }
  }

  void _showError(int attempt, {required bool isConfigurationError}) {
    if (!mounted || attempt != _attempt) {
      return;
    }
    setState(() {
      _runtime = null;
      _isLoading = false;
      _isConfigurationError = isConfigurationError;
    });
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _isConfigurationError = false;
    });
    unawaited(_initialize(++_attempt));
  }

  @override
  Widget build(BuildContext context) {
    final runtime = _runtime;
    if (runtime != null) {
      return ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(runtime.repository),
        ],
        child: ClerkAuthRoot(
          runtime: runtime.clerk,
          child: const FamilyCareApp(),
        ),
      );
    }

    return _BootstrapFrame(
      child: _isLoading
          ? const _BootstrapLoading()
          : _BootstrapError(
              isConfigurationError: _isConfigurationError,
              onRetry: _retry,
            ),
    );
  }
}

class _BootstrapConfigurationException implements Exception {
  const _BootstrapConfigurationException();
}

class _BootstrapFrame extends StatelessWidget {
  const _BootstrapFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }
}

class _BootstrapLoading extends StatelessWidget {
  const _BootstrapLoading();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = AppThemeExtension.of(context);

    return Center(
      child: Semantics(
        label: l10n.loading,
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: tokens.spacing.lg),
            Text(l10n.loading, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}

class _BootstrapError extends StatelessWidget {
  const _BootstrapError({
    required this.isConfigurationError,
    required this.onRetry,
  });

  final bool isConfigurationError;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ErrorState(
      title: l10n.startupErrorTitle,
      message: isConfigurationError
          ? l10n.startupConfigErrorMessage
          : l10n.startupErrorMessage,
      onRetry: onRetry,
    );
  }
}
