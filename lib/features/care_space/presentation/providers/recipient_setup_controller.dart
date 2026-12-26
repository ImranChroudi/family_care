import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum RelationshipChoice { dad, mom, parent, partner, other }

extension RelationshipChoiceX on RelationshipChoice {
  String chipLabel(AppLocalizations l10n) => switch (this) {
    RelationshipChoice.dad => l10n.relationshipDad,
    RelationshipChoice.mom => l10n.relationshipMom,
    RelationshipChoice.parent => l10n.relationshipParent,
    RelationshipChoice.partner => l10n.relationshipPartner,
    RelationshipChoice.other => l10n.relationshipOtherLovedOne,
  };
}

enum RecipientSetupFieldError {
  nameRequired,
  nameTooLong,
  relationshipRequired,
  relationshipTooLong,
}

abstract final class RecipientSetupValidator {
  static RecipientSetupFieldError? validateRecipientName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return RecipientSetupFieldError.nameRequired;
    }
    if (trimmed.length > 100) {
      return RecipientSetupFieldError.nameTooLong;
    }
    return null;
  }

  static RecipientSetupFieldError? validateCustomRelationship(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return RecipientSetupFieldError.relationshipRequired;
    }
    if (trimmed.length > 40) {
      return RecipientSetupFieldError.relationshipTooLong;
    }
    return null;
  }
}

String recipientSetupFieldErrorMessage(
  AppLocalizations l10n,
  RecipientSetupFieldError error,
) {
  return switch (error) {
    RecipientSetupFieldError.nameRequired => l10n.recipientNameRequired,
    RecipientSetupFieldError.nameTooLong => l10n.recipientNameTooLong,
    RecipientSetupFieldError.relationshipRequired =>
      l10n.relationshipCustomRequired,
    RecipientSetupFieldError.relationshipTooLong => l10n.relationshipTooLong,
  };
}

String careSpaceFailureMessage(
  AppLocalizations l10n,
  CareSpaceFailureCode code,
) {
  return switch (code) {
    CareSpaceFailureCode.alreadyHasSpace => l10n.careSpaceErrorAlreadyHasSpace,
    CareSpaceFailureCode.invalidInput => l10n.careSpaceErrorInvalidInput,
    CareSpaceFailureCode.unauthenticated => l10n.careSpaceErrorUnauthenticated,
    CareSpaceFailureCode.permissionDenied =>
      l10n.careSpaceErrorPermissionDenied,
    CareSpaceFailureCode.unavailable => l10n.careSpaceErrorUnavailable,
    CareSpaceFailureCode.invalidData => l10n.careSpaceErrorInvalidData,
    CareSpaceFailureCode.unknown => l10n.careSpaceErrorUnknown,
  };
}

/// Builds the space name shown elsewhere; the setup page does not ask for one.
String buildFamilySpaceName(AppLocalizations l10n, String recipientName) {
  final trimmedName = recipientName.trim();
  final candidate = l10n.familyOfName(trimmedName);
  // createFamilySpace validates spaceName at 100 characters.
  return candidate.length <= 100 ? candidate : trimmedName;
}

class RecipientSetupState {
  const RecipientSetupState({this.isLoading = false, this.failureCode});

  final bool isLoading;
  final CareSpaceFailureCode? failureCode;
}

final recipientSetupControllerProvider =
    NotifierProvider.autoDispose<RecipientSetupController, RecipientSetupState>(
      RecipientSetupController.new,
    );

class RecipientSetupController extends Notifier<RecipientSetupState> {
  @override
  RecipientSetupState build() => const RecipientSetupState();

  Future<bool> submit({
    required AuthUser user,
    required String recipientName,
    required String relationshipLabel,
    required String spaceName,
  }) async {
    if (state.isLoading) {
      return false;
    }
    state = const RecipientSetupState(isLoading: true);

    final trimmedName = user.fullName.trim();
    final result = await ref
        .read(careSpaceRepositoryProvider)
        .createFamilySpace(
          spaceName: spaceName.trim(),
          recipientName: recipientName.trim(),
          relationshipLabel: relationshipLabel.trim(),
          fullName: trimmedName.isEmpty ? user.email.trim() : trimmedName,
        );
    if (!ref.mounted) {
      return false;
    }

    switch (result) {
      case CreateFamilySpaceSuccess():
        ref.invalidate(spaceMembershipProvider(user.uid));
        state = const RecipientSetupState();
        return true;
      case CreateFamilySpaceFailure(:final code):
        if (code == CareSpaceFailureCode.alreadyHasSpace) {
          ref.invalidate(spaceMembershipProvider(user.uid));
        }
        state = RecipientSetupState(failureCode: code);
        return false;
    }
  }
}
