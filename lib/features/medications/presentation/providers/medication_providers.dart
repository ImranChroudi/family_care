import 'dart:async';

import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/features/medications/domain/entities/dose.dart';
import 'package:app_medicament/features/medications/domain/entities/medication.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/domain/value_objects/medication_draft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef MedicationQuery = ({String spaceId, String medicationId});
typedef TodayDosesQuery = ({String spaceId, String localDate});
typedef HistoryDosesQuery = ({String spaceId, String todayLocalDate});
typedef MedicationTimePicker = Future<TimeOfDay?> Function(
  BuildContext context,
  TimeOfDay initialTime,
);

const int historyPageSize = 20;

final medicationsListProvider = StreamProvider.autoDispose
    .family<MedicationsResult, String>((ref, spaceId) {
      return ref
          .watch(medicationRepositoryProvider)
          .watchMedications(spaceId: spaceId);
    });

final medicationDetailsProvider = FutureProvider.autoDispose
    .family<MedicationResult, MedicationQuery>((ref, query) {
      return ref
          .watch(medicationRepositoryProvider)
          .fetchMedication(
            spaceId: query.spaceId,
            medicationId: query.medicationId,
          );
    });

final medicationDosesProvider = FutureProvider.autoDispose
    .family<DosesResult, MedicationQuery>((ref, query) {
      return ref
          .watch(medicationRepositoryProvider)
          .fetchMedicationDoses(
            spaceId: query.spaceId,
            medicationId: query.medicationId,
            limit: 10,
          );
    });

/// Dose snapshots do not store instructions; the dose list enriches cards from
/// the cached medication document when it is available.
final medicationInstructionsProvider = Provider.autoDispose
    .family<String?, MedicationQuery>((ref, query) {
      final result = ref.watch(medicationDetailsProvider(query)).value;
      if (result is MedicationLoaded) {
        return result.medication?.instructions;
      }
      return null;
    });

final todayDosesProvider = StreamProvider.autoDispose
    .family<DosesResult, TodayDosesQuery>((ref, query) {
      return ref
          .watch(medicationRepositoryProvider)
          .watchTodayDoses(spaceId: query.spaceId, localDate: query.localDate);
    });

final medicationTimePickerProvider = Provider<MedicationTimePicker>((ref) {
  return (context, initialTime) => showTimePicker(
    context: context,
    initialTime: initialTime,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: child ?? const SizedBox.shrink(),
    ),
  );
});

/// Bumped after a successful dose confirmation so paginated History reloads
/// from Firestore instead of guessing the server time or confirmer.
final doseConfirmationVersionProvider =
    NotifierProvider<DoseConfirmationVersionController, int>(
      DoseConfirmationVersionController.new,
    );

class DoseConfirmationVersionController extends Notifier<int> {
  @override
  int build() => 0;

  void bump() {
    state = state + 1;
  }
}

class ConfirmDoseState {
  const ConfirmDoseState({
    this.confirmingDoseIds = const <String>{},
    this.failures = const <String, MedicationFailureCode>{},
  });

  final Set<String> confirmingDoseIds;
  final Map<String, MedicationFailureCode> failures;

  bool isConfirming(String doseId) => confirmingDoseIds.contains(doseId);

  MedicationFailureCode? failureFor(String doseId) => failures[doseId];

  bool get hasUnavailableFailure =>
      failures.values.contains(MedicationFailureCode.unavailable);
}

final confirmDoseControllerProvider =
    NotifierProvider.autoDispose<ConfirmDoseController, ConfirmDoseState>(
      ConfirmDoseController.new,
    );

class ConfirmDoseController extends Notifier<ConfirmDoseState> {
  @override
  ConfirmDoseState build() => const ConfirmDoseState();

  /// Confirms one dose through `confirmDose`. A per-dose in-flight lock blocks
  /// double taps, and the UI status is never updated optimistically.
  Future<bool> confirm({
    required String spaceId,
    required String doseId,
  }) async {
    if (state.isConfirming(doseId)) {
      return false;
    }
    final failures = Map<String, MedicationFailureCode>.from(state.failures)
      ..remove(doseId);
    state = ConfirmDoseState(
      confirmingDoseIds: Set<String>.unmodifiable({
        ...state.confirmingDoseIds,
        doseId,
      }),
      failures: Map<String, MedicationFailureCode>.unmodifiable(failures),
    );

    final result = await ref
        .read(medicationRepositoryProvider)
        .confirmDose(spaceId: spaceId, doseId: doseId);
    if (!ref.mounted) {
      return false;
    }

    final confirming = Set<String>.from(state.confirmingDoseIds)
      ..remove(doseId);
    final updatedFailures = Map<String, MedicationFailureCode>.from(
      state.failures,
    )..remove(doseId);
    switch (result) {
      case ConfirmDoseSuccess():
        state = ConfirmDoseState(
          confirmingDoseIds: Set<String>.unmodifiable(confirming),
          failures: Map<String, MedicationFailureCode>.unmodifiable(
            updatedFailures,
          ),
        );
        ref.read(doseConfirmationVersionProvider.notifier).bump();
        return true;
      case ConfirmDoseFailed(:final code):
        updatedFailures[doseId] = code;
        state = ConfirmDoseState(
          confirmingDoseIds: Set<String>.unmodifiable(confirming),
          failures: Map<String, MedicationFailureCode>.unmodifiable(
            updatedFailures,
          ),
        );
        return false;
    }
  }
}

class HistoryDosesState {
  const HistoryDosesState({
    this.doses = const <Dose>[],
    this.isLoadingInitial = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.nextPageToken,
    this.initialFailureCode,
    this.loadMoreFailureCode,
  });

  final List<Dose> doses;
  final bool isLoadingInitial;
  final bool isLoadingMore;
  final bool hasMore;
  final DosePageToken? nextPageToken;
  final MedicationFailureCode? initialFailureCode;
  final MedicationFailureCode? loadMoreFailureCode;

  bool get isOffline =>
      initialFailureCode == MedicationFailureCode.unavailable ||
      loadMoreFailureCode == MedicationFailureCode.unavailable;
}

final historyDosesControllerProvider = NotifierProvider.autoDispose
    .family<HistoryDosesController, HistoryDosesState, HistoryDosesQuery>(
      HistoryDosesController.new,
    );

class HistoryDosesController extends Notifier<HistoryDosesState> {
  HistoryDosesController(this.query);

  final HistoryDosesQuery query;
  int _generation = 0;

  @override
  HistoryDosesState build() {
    ref.watch(doseConfirmationVersionProvider);
    final generation = ++_generation;
    unawaited(_loadInitial(generation));
    return const HistoryDosesState(isLoadingInitial: true);
  }

  Future<void> _loadInitial(int generation) async {
    final result = await ref
        .read(medicationRepositoryProvider)
        .fetchHistoryDoses(
          spaceId: query.spaceId,
          todayLocalDate: query.todayLocalDate,
          pageSize: historyPageSize,
        );
    if (!ref.mounted || generation != _generation) {
      return;
    }
    switch (result) {
      case DosePageLoaded(:final doses, :final hasMore, :final nextPageToken):
        state = HistoryDosesState(
          doses: doses,
          hasMore: hasMore,
          nextPageToken: nextPageToken,
        );
      case DosePageFailed(:final code):
        state = HistoryDosesState(initialFailureCode: code);
    }
  }

  Future<void> loadMore() async {
    final current = state;
    final token = current.nextPageToken;
    if (current.isLoadingInitial ||
        current.isLoadingMore ||
        current.initialFailureCode != null ||
        !current.hasMore ||
        token == null) {
      return;
    }
    final generation = _generation;
    state = HistoryDosesState(
      doses: current.doses,
      isLoadingMore: true,
      hasMore: current.hasMore,
      nextPageToken: token,
    );
    final result = await ref
        .read(medicationRepositoryProvider)
        .fetchHistoryDoses(
          spaceId: query.spaceId,
          todayLocalDate: query.todayLocalDate,
          pageSize: historyPageSize,
          pageToken: token,
        );
    if (!ref.mounted || generation != _generation) {
      return;
    }
    switch (result) {
      case DosePageLoaded(:final doses, :final hasMore, :final nextPageToken):
        final seenIds = {for (final dose in state.doses) dose.id};
        state = HistoryDosesState(
          doses: [
            ...state.doses,
            for (final dose in doses)
              if (seenIds.add(dose.id)) dose,
          ],
          hasMore: hasMore,
          nextPageToken: nextPageToken,
        );
      case DosePageFailed(:final code):
        state = HistoryDosesState(
          doses: current.doses,
          hasMore: current.hasMore,
          nextPageToken: token,
          loadMoreFailureCode: code,
        );
    }
  }
}

class MedicationFormState {
  const MedicationFormState({this.isSaving = false, this.failureCode});

  final bool isSaving;
  final MedicationFailureCode? failureCode;
}

final medicationFormControllerProvider =
    NotifierProvider.autoDispose<MedicationFormController, MedicationFormState>(
      MedicationFormController.new,
    );

class MedicationFormController extends Notifier<MedicationFormState> {
  @override
  MedicationFormState build() => const MedicationFormState();

  Future<SaveMedicationResult?> save({
    required String spaceId,
    required String createdByUid,
    required MedicationDraft draft,
    Medication? existing,
  }) async {
    if (state.isSaving) {
      return null;
    }
    state = const MedicationFormState(isSaving: true);
    final repository = ref.read(medicationRepositoryProvider);
    final result = existing == null
        ? await repository.createMedication(
            spaceId: spaceId,
            createdByUid: createdByUid,
            draft: draft,
          )
        : await repository.updateMedication(
            spaceId: spaceId,
            existing: existing,
            draft: draft,
          );
    if (!ref.mounted) {
      return result;
    }
    switch (result) {
      case MedicationSaved():
        state = const MedicationFormState();
      case MedicationSaveFailed(:final code):
        state = MedicationFormState(failureCode: code);
    }
    return result;
  }
}
