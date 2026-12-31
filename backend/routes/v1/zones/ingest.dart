import 'package:backend/app_container.dart';
import 'package:backend/middleware/auth.dart';
import 'package:backend/util/json_response.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:zones_api_client/zones_api_client.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: 405);
  }
  await ensureContainer();
  final userId = authenticatedUserId(context);
  if (userId == null) return unauthorized();

  try {
    final version = await AppContainer.instance.zoneIngestService
        .ingestAndPublish(
          outputPath: AppContainer.instance.config.zoneFeedPath,
        );
    return jsonOk({'zoneVersion': version});
  } on MadhelException catch (error) {
    return jsonError(502, '$error');
  } on OpenAipException catch (error) {
    return jsonError(502, '$error');
  }
}
