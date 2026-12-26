import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/features/care_space/domain/repositories/invitation_repository.dart';
import 'package:app_medicament/features/care_space/presentation/providers/invitation_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum InviteEmailError { required, invalid, tooLong, duplicate }

abstract final class InviteEmailValidator {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String normalize(String raw) => raw.trim().toLowerCase();

  static InviteEmailError? validate(
    String? value, {
    required List<String> existing,
  }) {
    final email = normalize(value ?? '');
    if (email.isEmpty) {
      return InviteEmailError.required;
    }
    if (email.length > 254) {
      return InviteEmailError.tooLong;
    }
    if (!_emailPattern.hasMatch(email)) {
      return InviteEmailError.invalid;
    }
    if (existing.contains(email)) {
      return InviteEmailError.duplicate;
    }
    return null;
  }
}

String inviteEmailErrorMessage(AppLocalizations l10n, InviteEmailError error) {
  return switch (error) {
    InviteEmailError.required => l10n.inviteEmailRequired,
    InviteEmailError.invalid => l10n.inviteEmailInvalid,
    InviteEmailError.tooLong => l10n.inviteEmailTooLong,
    InviteEmailError.duplicate => l10n.inviteEmailDuplicate,
  };
}

String invitationFailureMessage(
  AppLocalizations l10n,
  InvitationFailureCode code,
) {
  return switch (code) {
    InvitationFailureCode.invalidInput => l10n.inviteErrorInvalidInput,
    InvitationFailureCode.invalidInvitation =>
      l10n.inviteErrorInvalidInvitation,
    InvitationFailureCode.wrongAccount => l10n.inviteErrorWrongAccount,
    InvitationFailureCode.permissionDenied => l10n.inviteErrorPermissionDenied,
    InvitationFailureCode.alreadyPending => l10n.inviteErrorAlreadyPending,
    InvitationFailureCode.unauthenticated => l10n.inviteErrorUnauthenticated,
    InvitationFailureCode.unavailable => l10n.inviteErrorUnavailable,
    InvitationFailureCode.invalidData => l10n.inviteErrorInvalidData,
    InvitationFailureCode.unknown => l10n.inviteErrorUnknown,
  };
}

class InvitationComposerState {
  const InvitationComposerState({
    this.emails = const [],
    this.isSending = false,
    this.failureCode,
  });

  final List<String> emails;
  final bool isSending;
  final InvitationFailureCode? failureCode;
}

final invitationComposerControllerProvider =
    NotifierProvider.autoDispose<
      InvitationComposerController,
      InvitationComposerState
    >(InvitationComposerController.new);

class InvitationComposerController extends Notifier<InvitationComposerState> {
  @override
  InvitationComposerState build() => const InvitationComposerState();

  InviteEmailError? addEmail(String raw) {
    if (state.isSending) {
      return null;
    }
    final error = InviteEmailValidator.validate(raw, existing: state.emails);
    if (error != null) {
      return error;
    }
    final email = InviteEmailValidator.normalize(raw);
    state = InvitationComposerState(
      emails: [...state.emails, email],
      isSending: false,
    );
    return null;
  }

  void removeEmail(String email) {
    if (state.isSending) {
      return;
    }
    state = InvitationComposerState(
      emails: [
        for (final existing in state.emails)
          if (existing != email) existing,
      ],
    );
  }

  /// Sends an invitation for every email currently in the list. Returns null
  /// on full success, or the first failure code; failed emails remain in the
  /// list so the user can retry them.
  Future<InvitationFailureCode?> send({
    required String spaceId,
    String role = 'caregiver',
  }) async {
    if (state.isSending) {
      return null;
    }
    final emails = List<String>.from(state.emails);
    if (emails.isEmpty) {
      state = const InvitationComposerState();
      return null;
    }

    state = InvitationComposerState(emails: emails, isSending: true);

    final failedEmails = <String>[];
    InvitationFailureCode? firstFailure;
    var anySuccess = false;

    for (final email in emails) {
      final result = await ref
          .read(invitationRepositoryProvider)
          .createInvitation(spaceId: spaceId, email: email, role: role);
      if (!ref.mounted) {
        return firstFailure;
      }
      switch (result) {
        case CreateInvitationSuccess():
          anySuccess = true;
        case CreateInvitationFailure(:final code):
          failedEmails.add(email);
          firstFailure ??= code;
      }
    }

    if (anySuccess) {
      ref.invalidate(pendingInvitationsProvider(spaceId));
    }

    if (failedEmails.isEmpty) {
      state = const InvitationComposerState();
      return null;
    }

    state = InvitationComposerState(
      emails: failedEmails,
      isSending: false,
      failureCode: firstFailure ?? InvitationFailureCode.unknown,
    );
    return state.failureCode;
  }
}
