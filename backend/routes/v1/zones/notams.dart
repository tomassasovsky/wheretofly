import 'package:backend/app_container.dart';
import 'package:backend/middleware/auth.dart';
import 'package:backend/util/json_response.dart';
import 'package:dart_frog/dart_frog.dart';

/// Temporary restrictions (NOTAMs) as a GeoJSON feed.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405);
  }
  await ensureContainer();
  final feed = await AppContainer.instance.notamService.getFeed();
  if (feed == null) return jsonError(503, 'NOTAMs unavailable');
  return Response(
    body: feed,
    headers: {'content-type': 'application/geo+json'},
  );
}
