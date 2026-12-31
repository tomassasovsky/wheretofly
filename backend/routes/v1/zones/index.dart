import 'package:backend/app_container.dart';
import 'package:backend/middleware/auth.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405);
  }
  await ensureContainer();

  final ifNoneMatch =
      context.request.headers['If-None-Match'] ??
      context.request.headers['if-none-match'];
  final feed = await AppContainer.instance.zoneService.getFeed(
    ifNoneMatch: ifNoneMatch,
  );
  if (feed.notModified) {
    return Response(statusCode: 304, headers: {'ETag': feed.etag});
  }
  final headers = {
    'content-type': 'application/geo+json',
    'ETag': feed.etag,
    'Vary': 'Accept-Encoding',
    'X-Zone-Version': feed.version,
    if (feed.updatedAt case final updatedAt?)
      'X-Zone-Updated-At': updatedAt.toUtc().toIso8601String(),
  };
  final compressed = feed.compressed;
  final accepted = context.request.headers['accept-encoding'] ?? '';
  if (compressed != null && accepted.contains('gzip')) {
    return Response.bytes(
      body: compressed,
      headers: {...headers, 'content-encoding': 'gzip'},
    );
  }
  return Response(body: feed.geojson, headers: headers);
}
