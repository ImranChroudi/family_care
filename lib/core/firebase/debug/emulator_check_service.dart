import 'package:app_medicament/core/firebase/firebase_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Temporary Task 3a check that talks to all four local emulators.
class EmulatorCheckService {
  const EmulatorCheckService(this.services);

  final FirebaseServices services;

  Future<void> signInAnonymously() async {
    final credential = await services.auth.signInAnonymously();
    if (credential.user == null) {
      throw StateError('Anonymous sign-in did not return a user.');
    }
  }

  Future<void> verifyFirestoreWriteAndRead() async {
    final uid = _requireUid();
    final document = services.firestore.collection('emulatorCheck').doc(uid);
    await document.set(<String, Object?>{
      'ok': true,
      'checkedAt': FieldValue.serverTimestamp(),
    });
    final snapshot = await document.get();
    final data = snapshot.data();
    if (data == null || data['ok'] != true) {
      throw StateError('Firestore read did not return the written value.');
    }
  }

  Future<void> verifyPingFunction() async {
    final response = await services.functions
        .httpsCallable('ping')
        .call<Object?>();
    final data = response.data;
    if (data is! Map<Object?, Object?> || data['ok'] != true) {
      throw StateError('The ping function did not return { ok: true }.');
    }
  }

  Future<void> verifyStorageUpload() async {
    final uid = _requireUid();
    final reference = services.storage.ref().child(
      'emulator-check/$uid/check.txt',
    );
    final snapshot = await reference.putString(
      'familycare-emulator-check',
      metadata: SettableMetadata(contentType: 'text/plain'),
    );
    if (snapshot.state != TaskState.success) {
      throw StateError('Storage upload did not complete.');
    }
  }

  String _requireUid() {
    final uid = services.auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Sign-in is required before this check.');
    }
    return uid;
  }
}
