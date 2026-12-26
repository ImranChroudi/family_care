import 'package:app_medicament/features/care_space/domain/value_objects/invitation_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InvitationCodeParser', () {
    test('parses a compact invitationId.token code', () {
      final code = InvitationCodeParser.parse('inv-1.abc_DEF-123');

      expect(code, isNotNull);
      expect(code!.invitationId, 'inv-1');
      expect(code.token, 'abc_DEF-123');
    });

    test('parses a full local link with a hash route', () {
      final code = InvitationCodeParser.parse(
        'http://127.0.0.1:7357/#/accept-invitation'
        '?invitationId=inv-1&token=tok_123',
      );

      expect(code, isNotNull);
      expect(code!.invitationId, 'inv-1');
      expect(code.token, 'tok_123');
    });

    test('parses a query string or regular URL query', () {
      final queryCode = InvitationCodeParser.parse(
        '?invitationId=inv-2&token=abc',
      );
      final urlCode = InvitationCodeParser.parse(
        'https://example.test/accept-invitation'
        '?invitationId=inv-2&token=abc',
      );

      expect(queryCode?.invitationId, 'inv-2');
      expect(queryCode?.token, 'abc');
      expect(urlCode?.invitationId, 'inv-2');
      expect(urlCode?.token, 'abc');
    });

    test('trims surrounding whitespace and percent-decodes values', () {
      final code = InvitationCodeParser.parse(
        '  http://127.0.0.1:7357/#/accept-invitation'
        '?invitationId=inv-1&token=tok%5F123  ',
      );

      expect(code?.invitationId, 'inv-1');
      expect(code?.token, 'tok_123');
    });

    test('rejects missing or malformed inputs', () {
      final invalid = [
        '',
        '   ',
        'inv-1',
        '.token',
        'inv-1.',
        'inv-1.tok.en',
        'inv/1.token',
        'inv 1.token',
        'inv-1.tok en',
        'http://127.0.0.1:7357/#/accept-invitation?invitationId=inv-1',
        'http://127.0.0.1:7357/#/accept-invitation?token=tok_123',
        'http://127.0.0.1:7357/#/accept-invitation?invitationId=inv/1&token=tok',
        '${'a' * 129}.token',
        'inv-1.${'a' * 513}',
      ];

      for (final raw in invalid) {
        expect(
          InvitationCodeParser.parse(raw),
          isNull,
          reason: 'Expected "$raw" to be rejected.',
        );
      }
    });
  });
}
