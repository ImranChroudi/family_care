import 'package:app_medicament/core/firebase/debug/emulator_check_service.dart';
import 'package:app_medicament/core/firebase/firebase_services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum EmulatorCheckStepStatus { idle, running, passed, failed }

class EmulatorCheckState {
  const EmulatorCheckState({
    this.isRunning = false,
    this.auth = EmulatorCheckStepStatus.idle,
    this.firestore = EmulatorCheckStepStatus.idle,
    this.functions = EmulatorCheckStepStatus.idle,
    this.storage = EmulatorCheckStepStatus.idle,
  });

  final bool isRunning;
  final EmulatorCheckStepStatus auth;
  final EmulatorCheckStepStatus firestore;
  final EmulatorCheckStepStatus functions;
  final EmulatorCheckStepStatus storage;

  EmulatorCheckState copyWith({
    bool? isRunning,
    EmulatorCheckStepStatus? auth,
    EmulatorCheckStepStatus? firestore,
    EmulatorCheckStepStatus? functions,
    EmulatorCheckStepStatus? storage,
  }) {
    return EmulatorCheckState(
      isRunning: isRunning ?? this.isRunning,
      auth: auth ?? this.auth,
      firestore: firestore ?? this.firestore,
      functions: functions ?? this.functions,
      storage: storage ?? this.storage,
    );
  }
}

final emulatorCheckControllerProvider =
    NotifierProvider<EmulatorCheckController, EmulatorCheckState>(
      EmulatorCheckController.new,
    );

/// Runs the four emulator checks sequentially and exposes each step result.
class EmulatorCheckController extends Notifier<EmulatorCheckState> {
  @override
  EmulatorCheckState build() => const EmulatorCheckState();

  Future<void> run() async {
    if (state.isRunning) {
      return;
    }

    final services = FirebaseServices.current;
    if (services == null) {
      state = const EmulatorCheckState(
        auth: EmulatorCheckStepStatus.failed,
        firestore: EmulatorCheckStepStatus.failed,
        functions: EmulatorCheckStepStatus.failed,
        storage: EmulatorCheckStepStatus.failed,
      );
      return;
    }

    final service = EmulatorCheckService(services);
    state = const EmulatorCheckState(
      isRunning: true,
      auth: EmulatorCheckStepStatus.running,
    );

    final authPassed = await _runStep(
      action: service.signInAnonymously,
      onRunning: () =>
          state = state.copyWith(auth: EmulatorCheckStepStatus.running),
      onPassed: () =>
          state = state.copyWith(auth: EmulatorCheckStepStatus.passed),
      onFailed: () =>
          state = state.copyWith(auth: EmulatorCheckStepStatus.failed),
    );
    if (!authPassed) {
      state = state.copyWith(isRunning: false);
      return;
    }

    await _runStep(
      action: service.verifyFirestoreWriteAndRead,
      onRunning: () =>
          state = state.copyWith(firestore: EmulatorCheckStepStatus.running),
      onPassed: () =>
          state = state.copyWith(firestore: EmulatorCheckStepStatus.passed),
      onFailed: () =>
          state = state.copyWith(firestore: EmulatorCheckStepStatus.failed),
    );
    await _runStep(
      action: service.verifyPingFunction,
      onRunning: () =>
          state = state.copyWith(functions: EmulatorCheckStepStatus.running),
      onPassed: () =>
          state = state.copyWith(functions: EmulatorCheckStepStatus.passed),
      onFailed: () =>
          state = state.copyWith(functions: EmulatorCheckStepStatus.failed),
    );
    await _runStep(
      action: service.verifyStorageUpload,
      onRunning: () =>
          state = state.copyWith(storage: EmulatorCheckStepStatus.running),
      onPassed: () =>
          state = state.copyWith(storage: EmulatorCheckStepStatus.passed),
      onFailed: () =>
          state = state.copyWith(storage: EmulatorCheckStepStatus.failed),
    );

    state = state.copyWith(isRunning: false);
  }

  Future<bool> _runStep({
    required Future<void> Function() action,
    required void Function() onRunning,
    required void Function() onPassed,
    required void Function() onFailed,
  }) async {
    onRunning();
    try {
      await action();
      onPassed();
      return true;
    } on Object {
      onFailed();
      return false;
    }
  }
}
