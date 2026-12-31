import 'package:backend/middleware/auth.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _MockRequestContext extends Mock implements RequestContext {}

void main() {
  group('accountRoutes', () {
    Future<int> statusOf(String path, {required bool enabled}) async {
      final context = _MockRequestContext();
      when(() => context.request).thenReturn(
        Request.get(Uri.parse('https://example.com$path')),
      );
      final handler = accountRoutes(enabled: enabled)((_) => Response());
      return (await handler(context)).statusCode;
    }

    for (final path in [
      '/v1/auth/signup',
      '/v1/%61uth/signup',
      '/v1/posts',
      '/v1/users/dash/follow',
      '/v1/messages/1',
      '/v1/groups',
      '/v1/notifications/preferences',
      '/v1/reports',
      '/v1/weather/alerts',
    ]) {
      test('closes $path when accounts are off', () async {
        expect(await statusOf(path, enabled: false), 404);
        expect(await statusOf(path, enabled: true), 200);
      });
    }

    for (final path in [
      '/',
      '/health',
      '/privacy',
      '/v1/zones',
      '/v1/zones/notams',
      '/v1/weather',
      '/v1/geocoding/search',
      '/v1/cron/zone_ingest',
    ]) {
      test('keeps $path open when accounts are off', () async {
        expect(await statusOf(path, enabled: false), 200);
      });
    }
  });
}
