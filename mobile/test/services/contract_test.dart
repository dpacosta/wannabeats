import 'package:flutter_test/flutter_test.dart';

/// Wire protocol tests for backend contracts
void main() {
  group('Backend Contract Tests', () {
    test('Auth callback response has required fields (legacy spotifyProfile)', () {
      final authResponse = {
        'accessToken': 'jwt_token',
        'expiresIn': 86400,
        'userId': 'spotify_user_id',
        'spotifyProfile': {
          'id': 'spotify_user_id',
          'displayName': 'User Name',
          'email': 'user@example.com',
          'country': 'US',
          'externalUrls': {},
        },
      };

      expect(authResponse, containsPair('accessToken', isNotEmpty));
      expect(authResponse, containsPair('expiresIn', greaterThan(0)));
      expect(authResponse, containsPair('userId', isNotEmpty));
      expect(authResponse['spotifyProfile'], containsPair('id', isNotEmpty));
    });

    test('Auth callback response supports new provider-neutral format', () {
      final authResponse = {
        'accessToken': 'jwt_token',
        'expiresIn': 86400,
        'userId': 'user_123',
        'provider': 'spotify',
        'externalProfile': {
          'id': 'spotify_user_id',
          'displayName': 'User Name',
          'email': 'user@example.com',
          'country': 'US',
          'externalUrls': {},
        },
      };

      expect(authResponse, containsPair('accessToken', isNotEmpty));
      expect(authResponse, containsPair('expiresIn', greaterThan(0)));
      expect(authResponse, containsPair('userId', isNotEmpty));
      expect(authResponse, containsPair('provider', 'spotify'));
      expect(authResponse['externalProfile'], containsPair('id', isNotEmpty));
    });

    test('Socket event payload structure', () {
      final sessionEvent = {
        'sessionId': 'socket_id',
        'reconnectToken': 'token',
        'hostId': 'h1',
        'trackId': 't1',
        'positionMs': 0,
      };

      expect(sessionEvent, containsPair('sessionId', isNotEmpty));
      expect(sessionEvent, containsPair('hostId', isNotEmpty));
      expect(sessionEvent, containsPair('trackId', isNotEmpty));
    });

    test('Host change payload has optional commentary', () {
      final hostChange = {
        'fromHostId': 'h1',
        'toHostId': 'h2',
        'transitionMs': 5000,
        'commentaryUrl': null,
        'commentaryDurationMs': null,
      };

      expect(hostChange, containsPair('toHostId', isNotEmpty));
      expect(hostChange, containsPair('transitionMs', greaterThan(0)));
    });
  });
}
