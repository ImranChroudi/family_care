/// Parsed invitation credentials returned by `createInvitation` / shown in the
/// local invitation link.
class InvitationCode {
  const InvitationCode({required this.invitationId, required this.token});

  final String invitationId;
  final String token;
}

/// Accepts a full invitation link, a query string with `invitationId` and
/// `token`, or a compact `invitationId.token` code pasted by the user.
abstract final class InvitationCodeParser {
  static final RegExp _invitationIdPattern = RegExp(r'^[A-Za-z0-9_-]{1,128}$');
  static final RegExp _tokenPattern = RegExp(r'^[A-Za-z0-9_-]{1,512}$');

  static InvitationCode? parse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final query = _extractQuery(trimmed);
    if (query != null) {
      final Map<String, String> parameters;
      try {
        parameters = Uri.splitQueryString(query);
      } on FormatException {
        return null;
      }
      final invitationId = parameters['invitationId']?.trim();
      final token = parameters['token']?.trim();
      if (_isValidInvitationId(invitationId) && _isValidToken(token)) {
        return InvitationCode(invitationId: invitationId!, token: token!);
      }
      return null;
    }

    final separator = trimmed.indexOf('.');
    if (separator <= 0 ||
        separator >= trimmed.length - 1 ||
        trimmed.indexOf('.', separator + 1) != -1) {
      return null;
    }
    final invitationId = trimmed.substring(0, separator);
    final token = trimmed.substring(separator + 1);
    if (!_isValidInvitationId(invitationId) || !_isValidToken(token)) {
      return null;
    }
    return InvitationCode(invitationId: invitationId, token: token);
  }

  static String? _extractQuery(String value) {
    final uri = Uri.tryParse(value);
    if (uri != null) {
      if (uri.hasQuery) {
        return uri.query;
      }
      if (uri.hasFragment) {
        final fragmentQueryStart = uri.fragment.indexOf('?');
        if (fragmentQueryStart != -1) {
          return uri.fragment.substring(fragmentQueryStart + 1);
        }
      }
    }
    if (value.startsWith('?')) {
      return value.substring(1);
    }
    final queryStart = value.indexOf('?');
    if (queryStart != -1) {
      return value.substring(queryStart + 1);
    }
    return null;
  }

  static bool _isValidInvitationId(String? value) {
    return value != null && _invitationIdPattern.hasMatch(value);
  }

  static bool _isValidToken(String? value) {
    return value != null && _tokenPattern.hasMatch(value);
  }
}
