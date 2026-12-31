import 'package:backend/app_container.dart';
import 'package:backend/middleware/auth.dart';
import 'package:backend/util/json_response.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:zones_api_client/zones_api_client.dart';

/// Cron endpoint to refresh the published zone GeoJSON feed.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: 405);
  }
  await ensureContainer();
  final config = AppContainer.instance.config;
  final secret = context.request.headers['x-cron-secret'];
  if (secret == null || secret != config.jwtSecret) {
    return jsonError(401, 'Unauthorized');
  }

  try {
    final version = await AppContainer.instance.zoneIngestService
        .ingestAndPublish(
          outputPath: config.zoneFeedPath,
        );
    return jsonOk({'zoneVersion': version});
  } on MadhelException catch (error) {
    return jsonError(502, '$error');
  } on OpenAipException catch (error) {
    return jsonError(502, '$error');
  }
}
