import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

/// A warning of the Servicio Meteorológico Nacional for some areas and hours.
class SmnAlert {
  /// Creates a warning.
  const SmnAlert({
    required this.event,
    required this.description,
    required this.severity,
    required this.onset,
    required this.expires,
    required this.polygons,
  });

  /// What is expected, such as "Tormentas".
  final String event;

  /// The text of the warning, in Spanish.
  final String description;

  /// Severity as CAP names it: Minor, Moderate, Severe or Extreme.
  final String severity;

  /// When the warning starts to apply.
  final DateTime onset;

  /// When the warning stops applying.
  final DateTime expires;

  /// Outlines of the areas, as latitude and longitude.
  final List<List<(double, double)>> polygons;

  /// Whether the warning is in force at a place and time.
  bool appliesTo({
    required double lat,
    required double lon,
    required DateTime at,
  }) =>
      !at.isBefore(onset) &&
      at.isBefore(expires) &&
      polygons.any((polygon) => _contains(polygon, lat, lon));

  static bool _contains(
    List<(double, double)> polygon,
    double lat,
    double lon,
  ) {
    var inside = false;
    for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final (latA, lonA) = polygon[i];
      final (latB, lonB) = polygon[j];
      if ((latA > lat) != (latB > lat) &&
          lon < (lonB - lonA) * (lat - latA) / (latB - latA) + lonA) {
        inside = !inside;
      }
    }
    return inside;
  }
}

/// Reads the warnings the SMN publishes: the alerts for the next days and the
/// very short-term notices.
class SmnAlertService {
  /// Creates a service that reads with [httpClient].
  SmnAlertService({http.Client? httpClient, DateTime Function()? now})
    : _http = httpClient ?? http.Client(),
      _now = now ?? DateTime.now;

  /// The two published lists. Each entry links to a CAP file.
  static final feeds = [
    Uri.https(_host, '/feeds/CAP/alertas/rss_alertaCAP.xml'),
    Uri.https(_host, '/feeds/CAP/avisocortoplazo/rss_acpCAP.xml'),
  ];

  /// How long the lists are used before they are read again.
  static const refreshAfter = Duration(minutes: 10);

  /// How long to wait after a failure.
  static const retryAfter = Duration(minutes: 2);

  /// How long the last lists still count when the SMN cannot be read.
  static const maxAge = Duration(hours: 1);

  static const _host = 'ssl.smn.gob.ar';
  static const _timeout = Duration(seconds: 6);

  final http.Client _http;
  final DateTime Function() _now;

  List<SmnAlert> _alerts = const [];
  DateTime? _readAt;
  DateTime? _failedAt;
  Future<void>? _refresh;

  /// The warnings in force at a point. `null` when the SMN could not be read,
  /// which does not mean that there are none.
  Future<List<SmnAlert>?> alertsAt({
    required double lat,
    required double lon,
  }) async {
    if (_isDue(_readAt, refreshAfter) && _isDue(_failedAt, retryAfter)) {
      await (_refresh ??= _read().whenComplete(() => _refresh = null));
    }
    if (_isDue(_readAt, maxAge)) return null;
    final now = _now();
    // The SMN repeats a warning in the list of each region.
    final byEvent = <String, SmnAlert>{};
    for (final alert in _alerts) {
      if (!alert.appliesTo(lat: lat, lon: lon, at: now)) continue;
      final known = byEvent[alert.event];
      if (known == null || _rank(alert) > _rank(known)) {
        byEvent[alert.event] = alert;
      }
    }
    return byEvent.values.toList();
  }

  static int _rank(SmnAlert alert) => const [
    'Minor',
    'Moderate',
    'Severe',
    'Extreme',
  ].indexOf(alert.severity);

  bool _isDue(DateTime? last, Duration wait) =>
      last == null || _now().difference(last) >= wait;

  Future<void> _read() async {
    try {
      final lists = await Future.wait(feeds.map(_readFeed));
      _alerts = [for (final list in lists) ...list];
      _readAt = _now();
      _failedAt = null;
    } on Object catch (error) {
      // A partial list would look like a place without warnings.
      _failedAt = _now();
      log('Could not read the SMN warnings: $error', name: 'SmnAlertService');
    }
  }

  Future<List<SmnAlert>> _readFeed(Uri feed) async {
    final document = await _get(feed);
    if (document.rootElement.localName != 'rss') {
      throw FormatException('$feed is not a list of warnings');
    }
    final files = <Uri>{};
    for (final item in document.findAllElements('item')) {
      final link = item.getElement('link')?.innerText.trim() ?? '';
      if (link.endsWith('.xml')) {
        final uri = Uri.parse(link);
        if (uri.host != _host) throw FormatException('Unexpected link: $link');
        files.add(uri);
      } else if (!item.innerText.contains('No se han emitido')) {
        // The list has one entry with this text when it is empty.
        throw FormatException('Warning without a file in $feed');
      }
    }
    final alerts = await Future.wait(files.map(_readAlerts));
    return [for (final list in alerts) ...list];
  }

  Future<List<SmnAlert>> _readAlerts(Uri file) async {
    final alert = (await _get(file)).rootElement;
    if (alert.localName != 'alert') {
      throw FormatException('$file is not a warning');
    }
    if (_text(alert, 'status') != 'Actual' ||
        _text(alert, 'msgType') == 'Cancel') {
      return const [];
    }
    return [
      for (final info in alert.findElements('info'))
        SmnAlert(
          event: _text(info, 'event') ?? 'Alerta',
          description: _text(info, 'description') ?? '',
          severity: _text(info, 'severity') ?? '',
          onset: DateTime.parse(
            _text(info, 'onset') ??
                _text(info, 'effective') ??
                _text(alert, 'sent')!,
          ),
          expires: DateTime.parse(_text(info, 'expires')!),
          polygons: [
            for (final polygon in info.findAllElements('polygon'))
              _parsePolygon(polygon.innerText),
          ],
        ),
    ];
  }

  static String? _text(XmlElement parent, String name) =>
      parent.getElement(name)?.innerText.trim();

  static List<(double, double)> _parsePolygon(String text) => [
    for (final point in text.trim().split(RegExp(r'\s+')))
      if (point.split(',') case [final lat, final lon])
        (double.parse(lat), double.parse(lon))
      else
        throw FormatException('Unexpected point: $point'),
  ];

  Future<XmlDocument> _get(Uri uri) async {
    final response = await _http.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', uri);
    }
    return XmlDocument.parse(utf8.decode(response.bodyBytes));
  }
}
