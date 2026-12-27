import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_record_repository.dart';
import 'package:app_medicament/features/documents/presentation/providers/health_record_providers.dart';
import 'package:app_medicament/features/documents/presentation/widgets/health_record_messages.dart';
import 'package:app_medicament/features/documents/presentation/widgets/health_record_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HealthRecordsPage extends ConsumerWidget {
  const HealthRecordsPage({super.key});

  static const Key pageKey = Key('health_records_page');
  static const Key privacyCardKey = Key('health_records_privacy_card');

  static Key categoryCardKey(HealthRecordCategory category) =>
      ValueKey('health_records_category_${category.wireValue}');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final membership = session is SessionSignedIn ? session.membership : null;
    if (session is! SessionSignedIn || membership == null) {
      return const SizedBox.shrink();
    }
    if (membership.role != SpaceRole.admin &&
        membership.role != SpaceRole.caregiver) {
      return const SizedBox.shrink();
    }

    final spaceId = membership.spaceId;
    final recordsAsync = ref.watch(healthRecordsProvider(spaceId));

    return KeyedSubtree(
      key: pageKey,
      child: recordsAsync.when(
        loading: () => const _HealthRecordsLoading(),
        error: (_, _) => _HealthRecordsError(
          code: HealthRecordFailureCode.unknown,
          message: l10n.healthRecordsLoadError,
          onRetry: () => ref.invalidate(healthRecordsProvider(spaceId)),
        ),
        data: (result) => switch (result) {
          HealthRecordsFailed(:final code) => _HealthRecordsError(
            code: code,
            message: l10n.healthRecordsLoadError,
            onRetry: () => ref.invalidate(healthRecordsProvider(spaceId)),
          ),
          HealthRecordsLoaded(:final records) => _HealthRecordsBody(
            records: records,
          ),
        },
      ),
    );
  }
}

class _HealthRecordsBody extends StatefulWidget {
  const _HealthRecordsBody({required this.records});

  final List<HealthRecord> records;

  @override
  State<_HealthRecordsBody> createState() => _HealthRecordsBodyState();
}

class _HealthRecordsBodyState extends State<_HealthRecordsBody> {
  HealthRecordCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final grouped = _groupByCategory(widget.records);
    final selectedCategory = _selectedCategory;
    final visibleCategories = selectedCategory == null
        ? HealthRecordCategory.values
        : [selectedCategory];

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? tokens.spacing.xl : tokens.spacing.lg,
        vertical: tokens.spacing.lg,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _PrivacyNoticeCard(),
              SizedBox(height: tokens.spacing.xl),
              Text(
                l10n.healthRecordsCategoriesTitle,
                style: theme.textTheme.titleMedium,
              ),
              SizedBox(height: tokens.spacing.sm),
              _CategorySummaryGrid(
                grouped: grouped,
                selectedCategory: _selectedCategory,
                onSelect: (category) {
                  setState(() {
                    _selectedCategory = _selectedCategory == category
                        ? null
                        : category;
                  });
                },
              ),
              SizedBox(height: tokens.spacing.xl),
              if (widget.records.isEmpty)
                EmptyState(
                  icon: Icons.folder_outlined,
                  title: l10n.healthRecordsEmptyTitle,
                  message: l10n.healthRecordsEmptyMessage,
                )
              else
                _GroupedRecordsList(
                  categories: visibleCategories,
                  grouped: grouped,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Map<HealthRecordCategory, List<HealthRecord>> _groupByCategory(
    List<HealthRecord> records,
  ) {
    final map = <HealthRecordCategory, List<HealthRecord>>{
      for (final category in HealthRecordCategory.values) category: [],
    };
    for (final record in records) {
      map[record.category]?.add(record);
    }
    return map;
  }
}

class _PrivacyNoticeCard extends StatelessWidget {
  const _PrivacyNoticeCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return Card(
      key: HealthRecordsPage.privacyCardKey,
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.lock_outline,
                size: tokens.iconStandard,
                color: theme.colorScheme.primary,
              ),
            ),
            SizedBox(width: tokens.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.healthRecordsPrivacyTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  SizedBox(height: tokens.spacing.xs),
                  Text(
                    l10n.healthRecordsPrivacyNote,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategorySummaryGrid extends StatelessWidget {
  const _CategorySummaryGrid({
    required this.grouped,
    required this.selectedCategory,
    required this.onSelect,
  });

  final Map<HealthRecordCategory, List<HealthRecord>> grouped;
  final HealthRecordCategory? selectedCategory;
  final ValueChanged<HealthRecordCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return Wrap(
      spacing: tokens.spacing.md,
      runSpacing: tokens.spacing.md,
      children: [
        for (final category in HealthRecordCategory.values)
          _CategorySummaryCard(
            category: category,
            label: healthRecordCategoryLabel(l10n, category),
            count: grouped[category]?.length ?? 0,
            selected: selectedCategory == category,
            onTap: () => onSelect(category),
            theme: theme,
          ),
      ],
    );
  }
}

class _CategorySummaryCard extends StatelessWidget {
  const _CategorySummaryCard({
    required this.category,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    required this.theme,
  });

  final HealthRecordCategory category;
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    final containerColor = selected
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.surface;

    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $count',
      child: Card(
        key: HealthRecordsPage.categoryCardKey(category),
        color: containerColor,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 152,
              minHeight: tokens.minTapTarget,
            ),
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      healthRecordCategoryIcon(category),
                      size: tokens.iconStandard,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  SizedBox(width: tokens.spacing.sm),
                  Flexible(
                    child: Text(label, style: theme.textTheme.titleMedium),
                  ),
                  SizedBox(width: tokens.spacing.sm),
                  Text(
                    '$count',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupedRecordsList extends StatelessWidget {
  const _GroupedRecordsList({required this.categories, required this.grouped});

  final List<HealthRecordCategory> categories;
  final Map<HealthRecordCategory, List<HealthRecord>> grouped;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    final sections = <Widget>[];
    for (final category in categories) {
      final items = grouped[category] ?? const <HealthRecord>[];
      if (items.isEmpty) {
        continue;
      }
      sections.add(
        Padding(
          padding: EdgeInsets.only(bottom: tokens.spacing.sm),
          child: Text(
            healthRecordCategoryLabel(l10n, category),
            style: theme.textTheme.titleMedium,
          ),
        ),
      );
      for (final record in items) {
        final appointmentId = record.appointmentId;
        sections.add(
          Padding(
            padding: EdgeInsets.only(bottom: tokens.spacing.md),
            child: HealthRecordTile(
              record: record,
              onTap: appointmentId == null
                  ? null
                  : () => context.push(
                      AppRoutes.appointmentDetailsPath(appointmentId),
                    ),
            ),
          ),
        );
      }
      sections.add(SizedBox(height: tokens.spacing.sm));
    }

    if (sections.isEmpty) {
      return EmptyState(
        icon: Icons.folder_outlined,
        title: l10n.healthRecordsEmptyTitle,
        message: l10n.healthRecordsEmptyMessage,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: sections,
    );
  }
}

class _HealthRecordsError extends StatelessWidget {
  const _HealthRecordsError({
    required this.code,
    required this.message,
    required this.onRetry,
  });

  final HealthRecordFailureCode code;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    return Column(
      children: [
        if (code == HealthRecordFailureCode.unavailable)
          Padding(
            padding: EdgeInsets.all(tokens.spacing.lg),
            child: const OfflineBanner(),
          ),
        Expanded(
          child: ErrorState(message: message, onRetry: onRetry),
        ),
      ],
    );
  }
}

class _HealthRecordsLoading extends StatelessWidget {
  const _HealthRecordsLoading();

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoadingSkeleton(height: 84, borderRadius: tokens.cardRadius),
          SizedBox(height: tokens.spacing.xl),
          const LoadingSkeleton(height: 24, width: 140),
          SizedBox(height: tokens.spacing.sm),
          LoadingSkeleton(height: 64, borderRadius: tokens.cardRadius),
          SizedBox(height: tokens.spacing.xl),
          LoadingSkeleton(height: 88, borderRadius: tokens.cardRadius),
          SizedBox(height: tokens.spacing.md),
          LoadingSkeleton(height: 88, borderRadius: tokens.cardRadius),
        ],
      ),
    );
  }
}
