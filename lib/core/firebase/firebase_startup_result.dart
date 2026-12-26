enum FirebaseStartupFailureKind { notConfigured, initializationFailed }

sealed class FirebaseStartupResult {
  const FirebaseStartupResult();
}

final class FirebaseStartupReady extends FirebaseStartupResult {
  const FirebaseStartupReady();
}

final class FirebaseStartupFailure extends FirebaseStartupResult {
  const FirebaseStartupFailure(this.kind);

  final FirebaseStartupFailureKind kind;
}
