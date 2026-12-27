import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/time/clock_providers.dart';
import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/core/widgets/app_text_field.dart';
import 'package:app_medicament/core/widgets/initials_avatar.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:app_medicament/features/appointments/domain/value_objects/appointment_draft.dart';
import 'package:app_medicament/features/appointments/presentation/providers/appointment_providers.dart';
import 'package:app_medicament/features/appointments/presentation/widgets/appointment_error_banner.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Add appointment form: name, doctor, date, time, location, accompanying
/// caregivers, notes. Stored times keep the recipient's time zone.
class AppointmentForm extends ConsumerStatefulWidget {
  const AppointmentForm({
    super.key,
    required this.spaceId,
    required this.createdByUid,
    required this.recipientId,
    required this.recipientTimeZone,
  });

  final String spaceId;
  final String createdByUid;
  final String recipientId;
  final String recipientTimeZone;

  static const Key titleFieldKey = Key('appointment_title_field');
  static const Key doctorFieldKey = Key('appointment_doctor_field');
  static const Key locationFieldKey = Key('appointment_location_field');
  static const Key notesFieldKey = Key('appointment_notes_field');
  static const Key datePickerKey = Key('appointment_date_picker');
  static const Key timePickerKey = Key('appointment_time_picker');
  static const Key dateErrorKey = Key('appointment_date_error');
  static const Key timeErrorKey = Key('appointment_time_error');
  static const Key caregiverErrorKey = Key('appointment_caregiver_error');
  static const Key caregiversRetryKey = Key('appointment_caregivers_retry');
  static const Key saveButtonKey = Key('appointment_save_button');
  static const Key discardDialogKey = Key('appointment_discard_dialog');
  static const Key discardConfirmKey = Key('appointment_discard_confirm');
  static const Key keepEditingKey = Key('appointment_keep_editing');

  static Key caregiverTileKey(String uid) =>
      ValueKey('appointment_caregiver_$uid');

  @override
  ConsumerState<AppointmentForm> createState() => _AppointmentFormState();
}

class _AppointmentFormState extends ConsumerState<AppointmentForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _doctorController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;
  final Set<String> _selectedCaregivers = <String>{};
  DateTime? _date;
  TimeOfDay? _time;
  bool _dateMissing = false;
  bool _timeMissing = false;
  AppointmentCaregiverError? _caregiverError;
  bool _hasUnsavedChanges = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController()..addListener(_markDirty);
    _doctorController = TextEditingController()..addListener(_markDirty);
    _locationController = TextEditingController()..addListener(_markDirty);
    _notesController = TextEditingController()..addListener(_markDirty);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _doctorController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (_hasUnsavedChanges) {
      return;
    }
    setState(() => _hasUnsavedChanges = true);
  }

  Future<void> _pickDate() async {
    if (ref.read(addAppointmentControllerProvider).isSaving) {
      return;
    }
    final now = ref.read(currentInstantProvider)();
    final localNow = recipientLocalTime(now, widget.recipientTimeZone);
    final initial =
        _date ?? DateTime(localNow.year, localNow.month, localNow.day);
    final picked = await ref.read(appointmentDatePickerProvider)(
      context,
      initial,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _date = DateTime(picked.year, picked.month, picked.day);
      _dateMissing = false;
      _hasUnsavedChanges = true;
    });
  }

  Future<void> _pickTime() async {
    if (ref.read(addAppointmentControllerProvider).isSaving) {
      return;
    }
    final initial = _time ?? const TimeOfDay(hour: 9, minute: 0);
    final picked = await ref.read(appointmentTimePickerProvider)(
      context,
      initial,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _time = picked;
      _timeMissing = false;
      _hasUnsavedChanges = true;
    });
  }

  void _toggleCaregiver(String uid) {
    if (ref.read(addAppointmentControllerProvider).isSaving) {
      return;
    }
    setState(() {
      if (_selectedCaregivers.contains(uid)) {
        _selectedCaregivers.remove(uid);
      } else if (_selectedCaregivers.length < AppointmentRules.maxCaregivers) {
        _selectedCaregivers.add(uid);
      }
      _caregiverError = null;
      _hasUnsavedChanges = true;
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final fieldsValid = _formKey.currentState?.validate() ?? false;
    final date = _date;
    final time = _time;
    final caregiverError = AppointmentRules.validateCaregivers(
      _selectedCaregivers,
    );
    setState(() {
      _dateMissing = date == null;
      _timeMissing = time == null;
      _caregiverError = caregiverError;
    });
    if (!fieldsValid ||
        date == null ||
        time == null ||
        caregiverError != null) {
      return;
    }
    if (ref.read(addAppointmentControllerProvider).isSaving) {
      return;
    }
    final draft = AppointmentDraft(
      recipientId: widget.recipientId,
      title: _titleController.text.trim(),
      clinicianName: AppointmentRules.normalizeOptional(_doctorController.text),
      location: AppointmentRules.normalizeOptional(_locationController.text),
      notes: AppointmentRules.normalizeOptional(_notesController.text),
      startsAt: recipientLocalDateTimeToUtc(
        localDate: date,
        hour: time.hour,
        minute: time.minute,
        timeZone: widget.recipientTimeZone,
      ),
      timeZone: widget.recipientTimeZone,
      caregiverUids: List<String>.unmodifiable(_selectedCaregivers),
    );
    final created = await ref
        .read(addAppointmentControllerProvider.notifier)
        .create(
          spaceId: widget.spaceId,
          createdByUid: widget.createdByUid,
          draft: draft,
        );
    if (!mounted) {
      return;
    }
    if (created) {
      _saved = true;
      _hasUnsavedChanges = false;
      if (context.canPop()) {
        context.pop(true);
      }
    } else if (ref.read(addAppointmentControllerProvider).failureCode == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.appointmentErrorUnknown)));
    }
  }

  Future<void> _handleBlockedPop() async {
    final l10n = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    final onError = Theme.of(context).colorScheme.onError;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: AppointmentForm.discardDialogKey,
        title: Text(l10n.appointmentDiscardTitle),
        content: Text(l10n.appointmentDiscardMessage),
        actions: [
          TextButton(
            key: AppointmentForm.keepEditingKey,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.appointmentKeepEditing),
          ),
          FilledButton(
            key: AppointmentForm.discardConfirmKey,
            style: FilledButton.styleFrom(
              backgroundColor: error,
              foregroundColor: onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.appointmentDiscardConfirm),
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
    final theme = Theme.of(context);
    final material = MaterialLocalizations.of(context);
    final addState = ref.watch(addAppointmentControllerProvider);
    final isSaving = addState.isSaving;
    final failureCode = addState.failureCode;
    final selectedDate = _date;
    final selectedTime = _time;
    final caregiverError = _caregiverError;
    final dateLabel = selectedDate == null
        ? l10n.appointmentFormPickDate
        : material.formatMediumDate(selectedDate);
    final timeLabel = selectedTime == null
        ? l10n.appointmentFormPickTime
        : material.formatTimeOfDay(selectedTime, alwaysUse24HourFormat: true);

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
                  if (failureCode == AppointmentFailureCode.unavailable) ...[
                    const OfflineBanner(),
                    SizedBox(height: tokens.spacing.md),
                  ],
                  Text(
                    l10n.appointmentsTimeZoneNote(widget.recipientTimeZone),
                    style: theme.textTheme.bodyMedium,
                  ),
                  SizedBox(height: tokens.spacing.lg),
                  AppTextField(
                    key: AppointmentForm.titleFieldKey,
                    controller: _titleController,
                    label: l10n.appointmentFormNameLabel,
                    enabled: !isSaving,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final error = AppointmentRules.validateTitle(value);
                      return error == null
                          ? null
                          : appointmentTextErrorMessage(
                              l10n: l10n,
                              error: error,
                              requiredMessage: l10n.appointmentNameRequired,
                              tooLongMessage: l10n.appointmentNameTooLong,
                            );
                    },
                  ),
                  SizedBox(height: tokens.spacing.md),
                  AppTextField(
                    key: AppointmentForm.doctorFieldKey,
                    controller: _doctorController,
                    label: l10n.appointmentFormDoctorLabel,
                    enabled: !isSaving,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final error = AppointmentRules.validateOptional(
                        value,
                        maxLength: AppointmentRules.maxClinicianNameLength,
                      );
                      return error == null
                          ? null
                          : appointmentTextErrorMessage(
                              l10n: l10n,
                              error: error,
                              requiredMessage: l10n.appointmentNameRequired,
                              tooLongMessage: l10n.appointmentDoctorTooLong,
                            );
                    },
                  ),
                  SizedBox(height: tokens.spacing.lg),
                  _FieldLabel(l10n.appointmentFormDateLabel),
                  SizedBox(height: tokens.spacing.xs),
                  OutlinedButton.icon(
                    key: AppointmentForm.datePickerKey,
                    onPressed: isSaving ? null : _pickDate,
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(dateLabel),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(
                        tokens.minTapTarget,
                        tokens.minTapTarget,
                      ),
                    ),
                  ),
                  _FieldError(
                    key: AppointmentForm.dateErrorKey,
                    text: _dateMissing ? l10n.appointmentDateRequired : null,
                  ),
                  SizedBox(height: tokens.spacing.md),
                  _FieldLabel(l10n.appointmentFormTimeLabel),
                  SizedBox(height: tokens.spacing.xs),
                  OutlinedButton.icon(
                    key: AppointmentForm.timePickerKey,
                    onPressed: isSaving ? null : _pickTime,
                    icon: const Icon(Icons.schedule),
                    label: Text(timeLabel),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(
                        tokens.minTapTarget,
                        tokens.minTapTarget,
                      ),
                    ),
                  ),
                  _FieldError(
                    key: AppointmentForm.timeErrorKey,
                    text: _timeMissing ? l10n.appointmentTimeRequired : null,
                  ),
                  SizedBox(height: tokens.spacing.md),
                  AppTextField(
                    key: AppointmentForm.locationFieldKey,
                    controller: _locationController,
                    label: l10n.appointmentFormLocationLabel,
                    enabled: !isSaving,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final error = AppointmentRules.validateOptional(
                        value,
                        maxLength: AppointmentRules.maxLocationLength,
                      );
                      return error == null
                          ? null
                          : appointmentTextErrorMessage(
                              l10n: l10n,
                              error: error,
                              requiredMessage: l10n.appointmentNameRequired,
                              tooLongMessage: l10n.appointmentLocationTooLong,
                            );
                    },
                  ),
                  SizedBox(height: tokens.spacing.lg),
                  _FieldLabel(l10n.appointmentFormCaregiversLabel),
                  SizedBox(height: tokens.spacing.xs),
                  Text(
                    l10n.appointmentFormCaregiversHelper,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: tokens.spacing.xs),
                  _CaregiversField(
                    spaceId: widget.spaceId,
                    enabled: !isSaving,
                    selectedUids: _selectedCaregivers,
                    errorText: caregiverError == null
                        ? null
                        : appointmentCaregiverErrorMessage(
                            l10n,
                            caregiverError,
                          ),
                    onToggle: _toggleCaregiver,
                  ),
                  SizedBox(height: tokens.spacing.md),
                  AppTextField(
                    key: AppointmentForm.notesFieldKey,
                    controller: _notesController,
                    label: l10n.appointmentFormNotesLabel,
                    enabled: !isSaving,
                    maxLines: 4,
                    keyboardType: TextInputType.multiline,
                    validator: (value) {
                      final error = AppointmentRules.validateOptional(
                        value,
                        maxLength: AppointmentRules.maxNotesLength,
                      );
                      return error == null
                          ? null
                          : appointmentTextErrorMessage(
                              l10n: l10n,
                              error: error,
                              requiredMessage: l10n.appointmentNameRequired,
                              tooLongMessage: l10n.appointmentNotesTooLong,
                            );
                    },
                  ),
                  if (failureCode != null) ...[
                    SizedBox(height: tokens.spacing.lg),
                    AppointmentErrorBanner(
                      message: appointmentFailureMessage(l10n, failureCode),
                    ),
                  ],
                  SizedBox(height: tokens.spacing.xl),
                  FilledButton(
                    key: AppointmentForm.saveButtonKey,
                    onPressed: isSaving ? null : _submit,
                    style: FilledButton.styleFrom(
                      minimumSize: Size.fromHeight(tokens.minTapTarget),
                    ),
                    child: isSaving
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: theme.colorScheme.onPrimary,
                                  semanticsLabel: l10n.appointmentFormSaving,
                                ),
                              ),
                              SizedBox(width: tokens.spacing.sm),
                              Text(l10n.appointmentFormSaving),
                            ],
                          )
                        : Text(l10n.appointmentFormSave),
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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.titleSmall);
  }
}

class _FieldError extends StatelessWidget {
  const _FieldError({super.key, required this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    final message = text;
    if (message == null) {
      return const SizedBox.shrink();
    }
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.xs),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
      ),
    );
  }
}

class _CaregiversField extends ConsumerWidget {
  const _CaregiversField({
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
    final async = ref.watch(spaceMembersProvider(spaceId));
    final error = errorText;

    Widget content;
    if (async.isLoading) {
      content = const LoadingSkeleton(height: 72);
    } else if (async.hasError) {
      content = _CaregiversLoadError(
        onRetry: () => ref.invalidate(spaceMembersProvider(spaceId)),
      );
    } else {
      content = switch (async.value) {
        MembersFailed() => _CaregiversLoadError(
          onRetry: () => ref.invalidate(spaceMembersProvider(spaceId)),
        ),
        MembersLoaded(:final members) => _CaregiverList(
          members: members,
          enabled: enabled,
          selectedUids: selectedUids,
          onToggle: onToggle,
        ),
        null => _CaregiversLoadError(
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
            padding: EdgeInsets.only(
              top: AppThemeExtension.of(context).spacing.xs,
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error,
                key: AppointmentForm.caregiverErrorKey,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
      ],
    );
  }
}

class _CaregiversLoadError extends StatelessWidget {
  const _CaregiversLoadError({required this.onRetry});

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
            l10n.appointmentCaregiversLoadError,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ),
        SizedBox(width: tokens.spacing.sm),
        TextButton(
          key: AppointmentForm.caregiversRetryKey,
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
        l10n.appointmentCaregiversRequired,
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }

    return Column(
      children: [
        for (final member in selectable)
          CheckboxListTile(
            key: AppointmentForm.caregiverTileKey(member.uid),
            value: selectedUids.contains(member.uid),
            onChanged:
                enabled &&
                    (selectedUids.contains(member.uid) ||
                        selectedUids.length < AppointmentRules.maxCaregivers)
                ? (_) => onToggle(member.uid)
                : null,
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
