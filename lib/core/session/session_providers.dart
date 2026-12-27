import 'dart:developer' as developer;

import 'package:app_medicament/core/firebase/firebase_services.dart';
import 'package:app_medicament/features/appointments/data/firebase_appointment_repository.dart';
import 'package:app_medicament/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:app_medicament/features/auth/data/firebase_auth_repository.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/auth/domain/repositories/auth_repository.dart';
import 'package:app_medicament/features/auth/domain/value_objects/auth_result.dart';
import 'package:app_medicament/features/care_space/data/firebase_care_space_repository.dart';
import 'package:app_medicament/features/care_space/data/firebase_family_task_repository.dart';
import 'package:app_medicament/features/care_space/data/firebase_invitation_repository.dart';
import 'package:app_medicament/features/care_space/data/firestore_member_repository.dart';
import 'package:app_medicament/features/care_space/data/firestore_space_membership_repository.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:app_medicament/features/care_space/domain/repositories/family_task_repository.dart';
import 'package:app_medicament/features/care_space/domain/repositories/invitation_repository.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/care_space/domain/repositories/space_membership_repository.dart';
import 'package:app_medicament/features/documents/data/firebase_health_record_repository.dart';
import 'package:app_medicament/features/documents/data/unavailable_document_services.dart';
import 'package:app_medicament/features/documents/domain/repositories/document_file_picker.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_document_platform.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_record_repository.dart';
import 'package:app_medicament/features/medications/data/firebase_medication_repository.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Repository dependencies are wired here so features never build Firebase
/// instances directly and tests can override both repositories.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final services = FirebaseServices.current;
  if (services == null) {
    throw StateError('Firebase services are not initialized.');
  }
  return FirebaseAuthRepository(services.auth);
});

final spaceMembershipRepositoryProvider = Provider<SpaceMembershipRepository>((
  ref,
) {
  final services = FirebaseServices.current;
  if (services == null) {
    throw StateError('Firebase services are not initialized.');
  }
  return FirestoreSpaceMembershipRepository(services.firestore);
});

final careSpaceRepositoryProvider = Provider<CareSpaceRepository>((ref) {
  final services = FirebaseServices.current;
  if (services == null) {
    throw StateError('Firebase services are not initialized.');
  }
  return FirebaseCareSpaceRepository(services.functions, services.firestore);
});

final invitationRepositoryProvider = Provider<InvitationRepository>((ref) {
  final services = FirebaseServices.current;
  if (services == null) {
    throw StateError('Firebase services are not initialized.');
  }
  return FirebaseInvitationRepository(services.functions, services.firestore);
});

final memberRepositoryProvider = Provider<MemberRepository>((ref) {
  final services = FirebaseServices.current;
  if (services == null) {
    throw StateError('Firebase services are not initialized.');
  }
  return FirestoreMemberRepository(services.firestore);
});

final familyTaskRepositoryProvider = Provider<FamilyTaskRepository>((ref) {
  final services = FirebaseServices.current;
  if (services == null) {
    throw StateError('Firebase services are not initialized.');
  }
  return FirebaseFamilyTaskRepository(services.firestore);
});

final appointmentRepositoryProvider = Provider<AppointmentRepository>((ref) {
  final services = FirebaseServices.current;
  if (services == null) {
    throw StateError('Firebase services are not initialized.');
  }
  return FirebaseAppointmentRepository(services.firestore);
});

final healthRecordRepositoryProvider = Provider<HealthRecordRepository>((ref) {
  final services = FirebaseServices.current;
  if (services == null) {
    throw StateError('Firebase services are not initialized.');
  }
  return FirebaseHealthRecordRepository(services.firestore, services.storage);
});

/// Placeholder until the platform file packages are approved (Task 12b).
final documentFilePickerProvider = Provider<DocumentFilePicker>((ref) {
  return const UnavailableDocumentFilePicker();
});

/// Placeholder until the platform viewer/saver packages are approved (Task 12b).
final healthDocumentPlatformProvider = Provider<HealthDocumentPlatform>((ref) {
  return const UnavailableHealthDocumentPlatform();
});

final medicationRepositoryProvider = Provider<MedicationRepository>((ref) {
  final services = FirebaseServices.current;
  if (services == null) {
    throw StateError('Firebase services are not initialized.');
  }
  return FirebaseMedicationRepository(services.firestore, services.functions);
});

final spaceMembersProvider = FutureProvider.autoDispose
    .family<MembersResult, String>((ref, spaceId) {
      return ref.watch(memberRepositoryProvider).fetchMembers(spaceId: spaceId);
    });

final authUserProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

final spaceMembershipProvider = FutureProvider.autoDispose
    .family<SpaceMembershipResult, String>((ref, uid) {
      return ref.watch(spaceMembershipRepositoryProvider).fetchMySpace(uid);
    });

typedef CareRecipientQuery = ({String spaceId, String uid});

final careRecipientProvider = FutureProvider.autoDispose
    .family<RecipientResult, CareRecipientQuery>((ref, query) {
      return ref
          .watch(careSpaceRepositoryProvider)
          .fetchPrimaryRecipient(spaceId: query.spaceId, uid: query.uid);
    });

/// High-level session used by the router and shared status widgets.
sealed class SessionState {
  const SessionState();
}

final class SessionLoading extends SessionState {
  const SessionLoading({this.hasUser = false});

  /// True while the signed-in user's space membership is being (re)loaded.
  final bool hasUser;
}

final class SessionFailure extends SessionState {
  const SessionFailure();
}

final class SessionSignedOut extends SessionState {
  const SessionSignedOut();
}

final class SessionSignedIn extends SessionState {
  const SessionSignedIn({required this.user, required this.membership});

  final AuthUser user;

  /// Null while the user has not created or joined a family space yet.
  final SpaceMembership? membership;
}

final sessionProvider = Provider<SessionState>((ref) {
  final auth = ref.watch(authUserProvider);
  if (auth.isLoading) {
    return const SessionLoading();
  }
  if (auth.hasError) {
    return const SessionFailure();
  }

  final user = auth.value;
  if (user == null) {
    return const SessionSignedOut();
  }

  final membershipAsync = ref.watch(spaceMembershipProvider(user.uid));
  if (membershipAsync.isLoading) {
    return const SessionLoading(hasUser: true);
  }
  if (membershipAsync.hasError) {
    return const SessionFailure();
  }

  final result = membershipAsync.value;
  return switch (result) {
    SpaceMembershipLoaded(:final membership) => SessionSignedIn(
      user: user,
      membership: membership,
    ),
    _ => const SessionFailure(),
  };
});

class SignOutState {
  const SignOutState({this.isLoading = false, this.hasError = false});

  final bool isLoading;
  final bool hasError;
}

final signOutControllerProvider =
    NotifierProvider.autoDispose<SignOutController, SignOutState>(
      SignOutController.new,
    );

class SignOutController extends Notifier<SignOutState> {
  @override
  SignOutState build() => const SignOutState();

  Future<void> signOut() async {
    if (state.isLoading) {
      return;
    }
    state = const SignOutState(isLoading: true);
    final result = await ref.read(authRepositoryProvider).signOut();
    if (!ref.mounted) {
      return;
    }
    if (result is AuthSuccess) {
      try {
        await ref.read(healthDocumentPlatformProvider).clearTemporaryFiles();
      } on Object {
        developer.log(
          'Failed to clear temporary document files at sign out.',
          name: 'SignOutController',
        );
      }
      if (!ref.mounted) {
        return;
      }
    }
    state = switch (result) {
      AuthSuccess() => const SignOutState(),
      AuthFailure() => const SignOutState(hasError: true),
    };
  }
}
