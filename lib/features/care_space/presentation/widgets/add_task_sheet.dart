import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/time/clock_providers.dart';
import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/core/widgets/app_text_field.dart';
import 'package:app_medicament/core/widgets/initials_avatar.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/domain/value_objects/family_task_draft.dart';
import 'package:app_medicament/features/care_space/presentation/providers/family_task_providers.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/care_space_error_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the Add task bottom sheet from the Family page.
Future<bool?> showAddTaskSheet(
  BuildContext context, {
  required String spaceId,
  required String currentUid,
  required List<SpaceMember> members,
  required String recipientTimeZone,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: AddTaskSheet(
        spaceId: spaceId,
        currentUid: currentUid,
        members: members,
        recipientTimeZone: recipientTimeZone,
      ),
    ),
  );
}

class AddTaskSheet extends ConsumerStatefulWidget {
  const AddTaskSheet({
    super.key,
    required this.spaceId,
    required this.currentUid,
    required this.members,
    required this.recipientTimeZone,
  });

  final String spaceId;
  final String currentUid;
  final List<SpaceMember> members;
  final String recipientTimeZone;

  static const Key sheetKey = Key('add_task_sheet');
  static const Key titleFieldKey = Key('task_title_field');
  static const Key assignButtonKey = Key('task_assign_button');
  static const Key errorBannerKey = Key('task_error_banner');

  static Key assigneeChipKey(String uid) => ValueKey('task_assignee_$uid');
  static Key dueChipKey(TaskDueOption option) =>
      ValueKey('task_due_${option.name}');

  @override
  ConsumerState<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends ConsumerState<AddTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  String? _selectedAssigneeUid;
  TaskDueOption _dueOption = TaskDueOption.none;
  DateTime? _pickedDate;
  bool _assigneeError = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    final members = widget.members;
    if (members.any((member) => member.uid == widget.currentUid)) {
      _selectedAssigneeUid = widget.currentUid;
    } else if (members.isNotEmpty) {
      _selectedAssigneeUid = members.first.uid;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _selectAssignee(String uid) async {
    setState(() {
      _selectedAssigneeUid = uid;
      _assigneeError = false;
    });
  }

  Future<void> _selectDueOption(TaskDueOption option) async {
    final now = ref.read(currentInstantProvider)();
    if (option != TaskDueOption.pickDate) {
      setState(() {
        _dueOption = option;
        _pickedDate = null;
      });
      return;
    }
    final localNow = recipientLocalTime(now, widget.recipientTimeZone);
    final initialDate = DateTime(localNow.year, localNow.month, localNow.day);
    final picked = await ref.read(taskDatePickerProvider)(context, initialDate);
    if (!mounted || picked == null) {
      return;
    }
    setState(() {
      _dueOption = TaskDueOption.pickDate;
      _pickedDate = picked;
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final valid = _formKey.currentState?.validate() ?? false;
    final selectedAssignee = _selectedAssigneeUid;
    if (selectedAssignee == null) {
      setState(() => _assigneeError = true);
    }
    if (!valid || selectedAssignee == null) {
      return;
    }
    if (ref.read(addTaskControllerProvider).isSaving) {
      return;
    }
    final now = ref.read(currentInstantProvider)();
    final dueAt = resolveTaskDueAt(
      option: _dueOption,
      pickedDate: _pickedDate,
      now: now,
      timeZone: widget.recipientTimeZone,
    );
    final draft = FamilyTaskDraft(
      title: _titleController.text.trim(),
      assignedToUid: selectedAssignee,
      dueAt: dueAt,
    );
    final created = await ref
        .read(addTaskControllerProvider.notifier)
        .create(
          spaceId: widget.spaceId,
          createdByUid: widget.currentUid,
          draft: draft,
        );
    if (!mounted) {
      return;
    }
    if (created) {
      Navigator.of(context).pop(true);
    } else if (ref.read(addTaskControllerProvider).failureCode == null) {
      // Defensive: a dropped request should not silently look saved.
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.taskErrorUnknown)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final material = MaterialLocalizations.of(context);
    final addState = ref.watch(addTaskControllerProvider);
    final failure = addState.failureCode;
    final pickedDate = _pickedDate;

    return SingleChildScrollView(
      key: AddTaskSheet.sheetKey,
      padding: EdgeInsetsDirectional.fromSTEB(
        tokens.spacing.lg,
        0,
        tokens.spacing.lg,
        tokens.spacing.xl,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.familyAddTask, style: theme.textTheme.titleLarge),
            SizedBox(height: tokens.spacing.lg),
            AppTextField(
              key: AddTaskSheet.titleFieldKey,
              controller: _titleController,
              label: l10n.taskTitleLabel,
              textInputAction: TextInputAction.done,
              enabled: !addState.isSaving,
              validator: (value) {
                final error = FamilyTaskRules.validateTitle(value);
                return error == null
                    ? null
                    : taskTitleErrorMessage(l10n, error);
              },
            ),
            SizedBox(height: tokens.spacing.lg),
            Text(l10n.taskAssigneeLabel, style: theme.textTheme.titleSmall),
            SizedBox(height: tokens.spacing.sm),
            Wrap(
              spacing: tokens.spacing.sm,
              runSpacing: tokens.spacing.sm,
              children: [
                for (final member in widget.members)
                  ChoiceChip(
                    key: AddTaskSheet.assigneeChipKey(member.uid),
                    avatar: InitialsAvatar(name: member.displayName, size: 24),
                    label: Text(member.displayName),
                    selected: _selectedAssigneeUid == member.uid,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    onSelected: addState.isSaving
                        ? null
                        : (_) => _selectAssignee(member.uid),
                  ),
              ],
            ),
            if (_assigneeError) ...[
              SizedBox(height: tokens.spacing.xs),
              Text(
                l10n.taskAssigneeRequired,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            SizedBox(height: tokens.spacing.lg),
            Text(l10n.taskDueLabel, style: theme.textTheme.titleSmall),
            SizedBox(height: tokens.spacing.sm),
            Wrap(
              spacing: tokens.spacing.sm,
              runSpacing: tokens.spacing.sm,
              children: [
                for (final option in TaskDueOption.values)
                  ChoiceChip(
                    key: AddTaskSheet.dueChipKey(option),
                    label: Text(_dueOptionLabel(l10n, option)),
                    selected: _dueOption == option,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    onSelected: addState.isSaving
                        ? null
                        : (_) => _selectDueOption(option),
                  ),
              ],
            ),
            if (_dueOption == TaskDueOption.pickDate && pickedDate != null) ...[
              SizedBox(height: tokens.spacing.xs),
              Text(
                l10n.taskDueOn(material.formatMediumDate(pickedDate)),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (failure != null) ...[
              SizedBox(height: tokens.spacing.lg),
              CareSpaceErrorBanner(
                key: AddTaskSheet.errorBannerKey,
                message: familyTaskFailureMessage(l10n, failure),
              ),
            ],
            SizedBox(height: tokens.spacing.xl),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: tokens.minTapTarget),
              child: FilledButton(
                key: AddTaskSheet.assignButtonKey,
                onPressed: addState.isSaving ? null : _submit,
                child: addState.isSaving
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              semanticsLabel: l10n.loading,
                            ),
                          ),
                          SizedBox(width: tokens.spacing.sm),
                          Text(l10n.taskAssigning),
                        ],
                      )
                    : Text(l10n.taskAssignButton),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _dueOptionLabel(AppLocalizations l10n, TaskDueOption option) {
    return switch (option) {
      TaskDueOption.none => l10n.taskDueNone,
      TaskDueOption.today => l10n.taskDueToday,
      TaskDueOption.tomorrow => l10n.taskDueTomorrow,
      TaskDueOption.thisWeek => l10n.taskDueThisWeek,
      TaskDueOption.pickDate => l10n.taskDuePickDate,
    };
  }
}
