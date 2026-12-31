import 'package:http/http.dart' as http;
import 'package:zones_api_client/src/notam_parser.dart';

/// Thrown when the NOTAMs cannot be read in full.
class NotamException implements Exception {
  const NotamException(this.message);
  final String message;
  @override
  String toString() => 'NotamException: $message';
}

/// Reads the current NOTAMs from ANAC's public page.
///
/// The page has no documented API: it answers a form with an HTML table, for
/// the session that a first request opens.
class NotamClient {
  NotamClient({
    http.Client? httpClient,
    Uri? baseUrl,
    this.timeout = const Duration(seconds: 15),
  })  : _httpClient = httpClient ?? http.Client(),
        _page = (baseUrl ?? Uri.parse('https://ais.anac.gob.ar'))
            .replace(path: '/notam');

  /// ANAC's codes for the notices of the five flight information regions:
  /// Ezeiza, Córdoba, Comodoro Rivadavia, Mendoza and Resistencia.
  static const regions = ['-EF', '-CF', '-VF', '-MF', '-RR'];

  final http.Client _httpClient;
  final Uri _page;
  final Duration timeout;

  /// The NOTAMs of every region.
  ///
  /// Throws a [NotamException] when any region fails: a partial list would look
  /// like an area without restrictions.
  Future<NotamParseResult> fetchAll() async {
    final session = await _send(() => _httpClient.get(_page));
    final cookie = session.headers['set-cookie']?.split(';').first;
    final results = [
      for (final region in regions) await _fetchRegion(region, cookie),
    ];
    return (
      zones: [for (final result in results) ...result.zones],
      withoutArea: [for (final result in results) ...result.withoutArea],
    );
  }

  Future<NotamParseResult> _fetchRegion(String region, String? cookie) async {
    final response = await _send(
      () => _httpClient.post(
        _page.replace(path: '${_page.path}/pib'),
        headers: {
          'X-Requested-With': 'XMLHttpRequest',
          'Referer': '$_page',
          if (cookie != null) 'Cookie': cookie,
        },
        body: {'indicador': region},
      ),
    );
    // Without this table the page changed, or answered with an error.
    if (!response.body.contains('id="pibdata"')) {
      throw NotamException('$region: unexpected response');
    }
    return NotamParser.parse(response.body);
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } catch (error) {
      throw NotamException('network error: $error');
    }
    if (response.statusCode != 200) {
      throw NotamException('HTTP ${response.statusCode}');
    }
    return response;
  }
}
