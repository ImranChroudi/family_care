import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/time/clock_providers.dart';
import 'package:app_medicament/core/widgets/app_text_field.dart';
import 'package:app_medicament/core/widgets/initials_avatar.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/medications/domain/entities/medication.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/domain/value_objects/medication_draft.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_messages.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_providers.dart';
import 'package:app_medicament/features/medications/presentation/widgets/medication_error_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Add / edit medication form. Prescription text is stored verbatim and the
/// exact-prescription note is always visible.
class MedicationForm extends ConsumerStatefulWidget {
  const MedicationForm({
    super.key,
    required this.spaceId,
    required this.createdByUid,
    required this.existing,
    required this.recipientId,
    required this.recipientTimeZone,
  });

  final String spaceId;
  final String createdByUid;
  final Medication? existing;
  final String recipientId;
  final String recipientTimeZone;

  static const Key nameFieldKey = Key('medication_name_field');
  static const Key dosageFieldKey = Key('medication_dosage_field');
  static const Key instructionsFieldKey = Key('medication_instructions_field');
  static const Key saveButtonKey = Key('medication_save_button');
  static const Key addTimeButtonKey = Key('medication_add_time');
  static const Key scheduleErrorKey = Key('medication_schedule_error');
  static const Key caregiverErrorKey = Key('medication_caregiver_error');
  static const Key formErrorBannerKey = Key('medication_form_error_banner');
  static const Key discardDialogKey = Key('medication_discard_dialog');
  static const Key discardConfirmKey = Key('medication_discard_confirm');
  static const Key keepEditingKey = Key('medication_keep_editing');
  static const Key caregiversRetryKey = Key('medication_caregivers_retry');

  static Key timePickerKey(int index) =>
      ValueKey('medication_time_picker_$index');
  static Key removeTimeKey(int index) =>
      ValueKey('medication_remove_time_$index');
  static Key recurrenceKey(int index, ScheduleRecurrence recurrence) =>
      ValueKey('medication_recurrence_${index}_${recurrence.name}');
  static Key weekdayKey(int index, int day) =>
      ValueKey('medication_weekday_${index}_$day');
  static Key caregiverTileKey(String uid) =>
      ValueKey('medication_caregiver_$uid');

  @override
  ConsumerState<MedicationForm> createState() => _MedicationFormState();
}

class _EditableSchedule {
  _EditableSchedule({
    this.existingScheduleId,
    this.time,
    this.recurrenceType = ScheduleRecurrence.daily,
    Set<int>? weekdays,
  }) : weekdays = weekdays ?? <int>{};

  final String? existingScheduleId;
  TimeOfDay? time;
  ScheduleRecurrence recurrenceType;
  final Set<int> weekdays;

  String get localTime {
    final value = time;
    if (value == null) {
      return '';
    }
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _MedicationFormState extends ConsumerState<MedicationForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _dosageController;
  late final TextEditingController _instructionsController;
  final List<_EditableSchedule> _schedules = [];
  final Set<String> _selectedCaregivers = <String>{};

  bool _hasUnsavedChanges = false;
  bool _saved = false;
  String? _scheduleError;
  String? _caregiverError;

  List<MedicationSchedule> get _existingSchedules =>
      widget.existing?.schedules ?? const <MedicationSchedule>[];

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '')
      ..addListener(_onTextChanged);
    _dosageController = TextEditingController(
      text: existing?.prescribedDosage ?? '',
    )..addListener(_onTextChanged);
    _instructionsController = TextEditingController(
      text: existing?.instructions ?? '',
    )..addListener(_onTextChanged);
    _selectedCaregivers.addAll(existing?.caregiverUids ?? const <String>[]);

    final activeSchedules = existing?.activeSchedules ?? const [];
    for (final schedule in activeSchedules) {
      _schedules.add(_editableScheduleFrom(schedule));
    }
    if (_schedules.isEmpty) {
      _schedules.add(_EditableSchedule());
    }
  }

  _EditableSchedule _editableScheduleFrom(MedicationSchedule schedule) {
    final parts = schedule.localTime.split(':');
    TimeOfDay? time;
    if (parts.length == 2) {
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour != null && minute != null) {
        time = TimeOfDay(hour: hour, minute: minute);
      }
    }
    return _EditableSchedule(
      existingScheduleId: schedule.id,
      time: time,
      recurrenceType: schedule.recurrenceType,
      weekdays: schedule.weekdays.toSet(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (_hasUnsavedChanges) {
      return;
    }
    setState(() => _hasUnsavedChanges = true);
  }

  void _markDirty() {
    _hasUnsavedChanges = true;
  }

  Set<String> _effectiveCaregivers(MembersResult? membersResult) {
    if (membersResult is! MembersLoaded) {
      return Set<String>.from(_selectedCaregivers);
    }
    final selectable = _selectableMembers(membersResult.members)
        .map((member) => member.uid)
        .toSet();
    return _selectedCaregivers.where(selectable.contains).toSet();
  }

  List<SpaceMember> _selectableMembers(List<SpaceMember> members) {
    return members
        .where(
          (member) =>
              member.status == MemberStatus.active &&
              (member.role == SpaceRole.admin ||
                  member.role == SpaceRole.caregiver),
        )
        .toList();
  }

  Future<void> _pickTime(int index) async {
    if (ref.read(medicationFormControllerProvider).isSaving) {
      return;
    }
    final current =
        _schedules[index].time ?? const TimeOfDay(hour: 8, minute: 0);
    final picked = await ref.read(medicationTimePickerProvider)(
      context,
      current,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _schedules[index].time = picked;
      _scheduleError = null;
      _markDirty();
    });
  }

  void _setRecurrence(int index, ScheduleRecurrence recurrence) {
    setState(() {
      _schedules[index].recurrenceType = recurrence;
      _scheduleError = null;
      _markDirty();
    });
  }

  void _toggleWeekday(int index, int day) {
    setState(() {
      final weekdays = _schedules[index].weekdays;
      if (!weekdays.remove(day)) {
        weekdays.add(day);
      }
      _scheduleError = null;
      _markDirty();
    });
  }

  void _addTimeRow() {
    setState(() {
      _schedules.add(_EditableSchedule());
      _scheduleError = null;
      _markDirty();
    });
  }

  void _removeTimeRow(int index) {
    setState(() {
      _schedules.removeAt(index);
      _scheduleError = null;
      _markDirty();
    });
  }

  void _toggleCaregiver(String uid) {
    setState(() {
      if (!_selectedCaregivers.remove(uid)) {
        _selectedCaregivers.add(uid);
      }
      _caregiverError = null;
      _markDirty();
    });
  }

  List<MedicationTimeInput> _scheduleInputs() {
    return [
      for (final schedule in _schedules)
        MedicationTimeInput(
          existingScheduleId: schedule.existingScheduleId,
          localTime: schedule.localTime,
          recurrenceType: schedule.recurrenceType,
          weekdays: schedule.weekdays.toList(),
        ),
    ];
  }

  Future<void> _save() async {
    if (ref.read(medicationFormControllerProvider).isSaving) {
      return;
    }
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    final formValid = _formKey.currentState?.validate() ?? false;
    final inputs = _scheduleInputs();
    final planError = MedicationRules.validateScheduleInputs(
      existingSchedules: _existingSchedules,
      inputs: inputs,
    );
    final membersResult = ref.read(spaceMembersProvider(widget.spaceId)).value;
    final caregivers = _effectiveCaregivers(membersResult).toList();
    final caregiverError = MedicationRules.validateCaregivers(caregivers);

    setState(() {
      _scheduleError = planError == null
          ? null
          : medicationSchedulePlanErrorMessage(l10n, planError);
      _caregiverError = caregiverError == null
          ? null
          : medicationCaregiverErrorMessage(l10n, caregiverError);
    });
    if (!formValid || planError != null || caregiverError != null) {
      return;
    }

    final now = ref.read(currentInstantProvider)();
    final plan = MedicationRules.planSchedules(
      existingSchedules: _existingSchedules,
      inputs: inputs,
      now: now,
      newId: (index) => 'schedule_${now.microsecondsSinceEpoch}_$index',
    );
    final draft = MedicationDraft(
      recipientId: widget.recipientId,
      name: _nameController.text,
      prescribedDosage: _dosageController.text,
      instructions: MedicationRules.normalizedOptionalInstructions(
        _instructionsController.text,
      ),
      status: widget.existing?.status ?? MedicationStatus.active,
      caregiverUids: caregivers,
      schedules: plan.schedules,
    );

    final result = await ref
        .read(medicationFormControllerProvider.notifier)
        .save(
          spaceId: widget.spaceId,
          createdByUid: widget.createdByUid,
          draft: draft,
          existing: widget.existing,
        );
    if (!mounted || result is! MedicationSaved) {
      return;
    }
    _saved = true;
    _hasUnsavedChanges = false;
    if (widget.existing == null) {
      context.pushReplacement(
        AppRoutes.medicationDetailsPath(result.medicationId),
      );
    } else {
      context.pop(true);
    }
  }

  Future<void> _handleBlockedPop() async {
    final l10n = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    final onError = Theme.of(context).colorScheme.onError;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: MedicationForm.discardDialogKey,
        title: Text(l10n.medicationDiscardTitle),
        content: Text(l10n.medicationDiscardMessage),
        actions: [
          TextButton(
            key: MedicationForm.keepEditingKey,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.medicationKeepEditing),
          ),
          FilledButton(
            key: MedicationForm.discardConfirmKey,
            style: FilledButton.styleFrom(
              backgroundColor: error,
              foregroundColor: onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.medicationDiscardConfirm),
          ),
        ],
      ),
    );
    if (discard != true || !mounted) {
      return;
    }
    setState(() {
      _saved = true;
      _hasUnsavedChanges = false;
    });
    if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final formState = ref.watch(medicationFormControllerProvider);
    final isSaving = formState.isSaving;
    final failureCode = formState.failureCode;
    final membersResult = ref.watch(spaceMembersProvider(widget.spaceId)).value;
    final effectiveCaregivers = _effectiveCaregivers(membersResult);

    return PopScope(
      canPop: !_hasUnsavedChanges || _saved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBlockedPop();
        }
      },
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _ExactPrescriptionNote(),
                  SizedBox(height: tokens.spacing.xl),
                  _SectionTitle(l10n.medicationSectionPrescription),
                  AppTextField(
                    key: MedicationForm.nameFieldKey,
                    controller: _nameController,
                    label: l10n.medicationNameLabel,
                    enabled: !isSaving,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final error = MedicationRules.validateName(value);
                      return error == null
                          ? null
                          : medicationTextErrorMessage(
                              l10n,
                              error,
                              isName: true,
                              isDosage: false,
                            );
                    },
                  ),
                  SizedBox(height: tokens.spacing.md),
                  AppTextField(
                    key: MedicationForm.dosageFieldKey,
                    controller: _dosageController,
                    label: l10n.medicationDosageLabel,
                    enabled: !isSaving,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final error = MedicationRules.validateDosage(value);
                      return error == null
                          ? null
                          : medicationTextErrorMessage(
                              l10n,
                              error,
                              isName: false,
                              isDosage: true,
                            );
                    },
                  ),
                  SizedBox(height: tokens.spacing.md),
                  AppTextField(
                    key: MedicationForm.instructionsFieldKey,
                    controller: _instructionsController,
                    label: l10n.medicationInstructionsLabel,
                    enabled: !isSaving,
                    maxLines: 4,
                    textInputAction: TextInputAction.newline,
                    validator: (value) {
                      final error = MedicationRules.validateInstructions(value);
                      return error == null
                          ? null
                          : medicationTextErrorMessage(
                              l10n,
                              error,
                              isName: false,
                              isDosage: false,
                            );
                    },
                  ),
                  SizedBox(height: tokens.spacing.xl),
                  _SectionTitle(l10n.medicationSectionTimes),
                  Text(
                    l10n.medicationsTimeZoneNote(widget.recipientTimeZone),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  SizedBox(height: tokens.spacing.sm),
                  _SchedulesEditor(
                    schedules: _schedules,
                    enabled: !isSaving,
                    errorText: _scheduleError,
                    onPickTime: _pickTime,
                    onRecurrenceChanged: _setRecurrence,
                    onToggleWeekday: _toggleWeekday,
                    onRemove: _removeTimeRow,
                    onAdd: _addTimeRow,
                  ),
                  SizedBox(height: tokens.spacing.xl),
                  _SectionTitle(l10n.medicationSectionCaregivers),
                  Text(
                    l10n.medicationCaregiversHelper,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  SizedBox(height: tokens.spacing.sm),
                  _CaregiversSection(
                    spaceId: widget.spaceId,
                    enabled: !isSaving,
                    selectedUids: effectiveCaregivers,
                    errorText: _caregiverError,
                    onToggle: _toggleCaregiver,
                  ),
                  if (failureCode != null) ...[
                    SizedBox(height: tokens.spacing.lg),
                    MedicationErrorBanner(
                      key: MedicationForm.formErrorBannerKey,
                      message: medicationFailureMessage(l10n, failureCode),
                    ),
                  ],
                  SizedBox(height: tokens.spacing.xl),
                  SizedBox(
                    height: tokens.minTapTarget,
                    child: FilledButton(
                      key: MedicationForm.saveButtonKey,
                      onPressed: isSaving ? null : _save,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isSaving) ...[
                            const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: tokens.spacing.sm),
                          ],
                          Text(
                            isSaving
                                ? l10n.medicationSaving
                                : l10n.medicationSave,
                          ),
                        ],
                      ),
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

class _ExactPrescriptionNote extends StatelessWidget {
  const _ExactPrescriptionNote();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(tokens.inputRadius),
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.info_outline,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            SizedBox(width: tokens.spacing.sm),
            Expanded(
              child: Text(
                l10n.medicationExactNote,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: AppThemeExtension.of(context).spacing.sm,
      ),
      child: Text(label, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _SchedulesEditor extends StatelessWidget {
  const _SchedulesEditor({
    required this.schedules,
    required this.enabled,
    required this.errorText,
    required this.onPickTime,
    required this.onRecurrenceChanged,
    required this.onToggleWeekday,
    required this.onRemove,
    required this.onAdd,
  });

  final List<_EditableSchedule> schedules;
  final bool enabled;
  final String? errorText;
  final ValueChanged<int> onPickTime;
  final void Function(int index, ScheduleRecurrence recurrence)
  onRecurrenceChanged;
  final void Function(int index, int day) onToggleWeekday;
  final ValueChanged<int> onRemove;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final canAdd = schedules.length < MedicationRules.maxSchedules;
    final error = errorText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < schedules.length; index++) ...[
          _ScheduleRow(
            key: ValueKey('medication_schedule_row_$index'),
            index: index,
            schedule: schedules[index],
            enabled: enabled,
            onPickTime: () => onPickTime(index),
            onRecurrenceChanged: (recurrence) =>
                onRecurrenceChanged(index, recurrence),
            onToggleWeekday: (day) => onToggleWeekday(index, day),
            onRemove: () => onRemove(index),
          ),
          SizedBox(height: tokens.spacing.md),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: MedicationForm.addTimeButtonKey,
            onPressed: enabled && canAdd ? onAdd : null,
            icon: const Icon(Icons.add),
            label: Text(l10n.medicationAddTime),
          ),
        ),
        if (error != null)
          Padding(
            padding: EdgeInsets.only(top: tokens.spacing.xs),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error,
                key: MedicationForm.scheduleErrorKey,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    super.key,
    required this.index,
    required this.schedule,
    required this.enabled,
    required this.onPickTime,
    required this.onRecurrenceChanged,
    required this.onToggleWeekday,
    required this.onRemove,
  });

  final int index;
  final _EditableSchedule schedule;
  final bool enabled;
  final VoidCallback onPickTime;
  final ValueChanged<ScheduleRecurrence> onRecurrenceChanged;
  final ValueChanged<int> onToggleWeekday;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final time = schedule.time;
    final timeLabel = time == null
        ? l10n.medicationChooseTime
        : MaterialLocalizations.of(context).formatTimeOfDay(
            time,
            alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
          );
    final isWeekdays = schedule.recurrenceType == ScheduleRecurrence.weekdays;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: MedicationForm.timePickerKey(index),
                    onPressed: enabled ? onPickTime : null,
                    icon: const Icon(Icons.schedule),
                    label: Text(timeLabel),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(
                        tokens.minTapTarget,
                        tokens.minTapTarget,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: tokens.spacing.sm),
                IconButton(
                  key: MedicationForm.removeTimeKey(index),
                  tooltip: l10n.medicationRemoveTime,
                  onPressed: enabled ? onRemove : null,
                  icon: const Icon(Icons.delete_outline),
                  constraints: BoxConstraints(
                    minWidth: tokens.minTapTarget,
                    minHeight: tokens.minTapTarget,
                  ),
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.sm),
            Text(
              l10n.medicationRecurrenceLabel,
              style: theme.textTheme.bodyMedium,
            ),
            SizedBox(height: tokens.spacing.xs),
            Wrap(
              spacing: tokens.spacing.sm,
              runSpacing: tokens.spacing.xs,
              children: [
                for (final recurrence in ScheduleRecurrence.values)
                  ChoiceChip(
                    key: MedicationForm.recurrenceKey(index, recurrence),
                    label: Text(
                      recurrence == ScheduleRecurrence.daily
                          ? l10n.medicationRecurrenceDaily
                          : l10n.medicationRecurrenceWeekdays,
                    ),
                    selected: schedule.recurrenceType == recurrence,
                    onSelected: enabled
                        ? (_) => onRecurrenceChanged(recurrence)
                        : null,
                  ),
              ],
            ),
            if (isWeekdays) ...[
              SizedBox(height: tokens.spacing.sm),
              Wrap(
                spacing: tokens.spacing.xs,
                runSpacing: tokens.spacing.xs,
                children: [
                  for (var day = DateTime.monday; day <= DateTime.sunday; day++)
                    FilterChip(
                      key: MedicationForm.weekdayKey(index, day),
                      label: Text(weekdayLabel(l10n, day)),
                      selected: schedule.weekdays.contains(day),
                      onSelected: enabled ? (_) => onToggleWeekday(day) : null,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CaregiversSection extends ConsumerWidget {
  const _CaregiversSection({
    required this.spaceId,
    required this.enabled,
    required this.selectedUids,
    required this.errorText,
    required this.onToggle,
  });

  final String spaceId;
  final bool enabled;
  final Set<String> selectedUids;
  final String? errorText;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final async = ref.watch(spaceMembersProvider(spaceId));
    final error = errorText;

    Widget content;
    if (async.isLoading) {
      content = const LoadingSkeleton(height: 72);
    } else if (async.hasError) {
      content = _CaregiverLoadError(
        onRetry: () => ref.invalidate(spaceMembersProvider(spaceId)),
      );
    } else {
      content = switch (async.value) {
        MembersFailed() => _CaregiverLoadError(
          onRetry: () => ref.invalidate(spaceMembersProvider(spaceId)),
        ),
        MembersLoaded(:final members) => _CaregiverList(
          members: members,
          enabled: enabled,
          selectedUids: selectedUids,
          onToggle: onToggle,
        ),
        null => _CaregiverLoadError(
          onRetry: () => ref.invalidate(spaceMembersProvider(spaceId)),
        ),
      };
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        content,
        if (error != null)
          Padding(
            padding: EdgeInsets.only(top: tokens.spacing.xs),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error,
                key: MedicationForm.caregiverErrorKey,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CaregiverLoadError extends StatelessWidget {
  const _CaregiverLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.medicationCaregiversLoadError,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ),
        SizedBox(width: tokens.spacing.sm),
        TextButton(
          key: MedicationForm.caregiversRetryKey,
          onPressed: onRetry,
          child: Text(l10n.retry),
        ),
      ],
    );
  }
}

class _CaregiverList extends StatelessWidget {
  const _CaregiverList({
    required this.members,
    required this.enabled,
    required this.selectedUids,
    required this.onToggle,
  });

  final List<SpaceMember> members;
  final bool enabled;
  final Set<String> selectedUids;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectable = members
        .where(
          (member) =>
              member.status == MemberStatus.active &&
              (member.role == SpaceRole.admin ||
                  member.role == SpaceRole.caregiver),
        )
        .toList();
    if (selectable.isEmpty) {
      return Text(
        l10n.medicationCaregiversRequired,
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }

    return Column(
      children: [
        for (final member in selectable)
          CheckboxListTile(
            key: MedicationForm.caregiverTileKey(member.uid),
            value: selectedUids.contains(member.uid),
            onChanged: enabled ? (_) => onToggle(member.uid) : null,
            title: Text(member.displayName),
            secondary: InitialsAvatar(
              name: member.displayName,
              size: 32,
              semanticLabel: member.displayName,
            ),
            contentPadding: EdgeInsets.zero,
          ),
      ],
    );
  }
}
