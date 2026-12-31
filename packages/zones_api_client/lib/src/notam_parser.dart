import 'package:zones_api_client/src/geo.dart';
import 'package:zones_api_client/src/models/zone_data.dart';
import 'package:zones_api_client/src/outline_buffer.dart';
import 'package:zones_api_client/src/zone_permission_ids.dart';

/// The zones of a list of NOTAMs, and the ones that name no area.
typedef NotamParseResult = ({
  List<ZoneData> zones,

  /// NOTAM numbers with no usable area, such as an obstacle or a radio out of
  /// service.
  List<String> withoutArea,
});

/// Parses the HTML table that ANAC's NOTAM page returns.
///
/// Every row has the NOTAM number, its validity (`Desde:`, `Hasta:`, in UTC)
/// and a free text with the area: `COORD GEO <position> ...`, as a polygon, as a
/// circle (`RDO 3NM`), or as a path with a width (`1000M WID`).
abstract final class NotamParser {
  static const _metersPerFoot = 0.3048;

  static const _spanishText = 'Versión en Español:';

  static final _row = RegExp(r'<tr\b.*?</tr>', dotAll: true);
  static final _paragraph = RegExp(r'<p\b[^>]*>(.*?)</p>', dotAll: true);
  static final _tag = RegExp('<[^>]+>');
  static final _position =
      RegExp(r'(\d{2})(\d{2})(\d{2})\s*S\s*[/ -]\s*(\d{3})(\d{2})(\d{2})\s*W');
  static final _radius = RegExp(r'(?:RDO|RADIUS)\s*(?:OF\s*)?(\d+(?:[.,]\d+)?)'
      r'\s*(NM|KM|M)\b');
  static final _width = RegExp(r'(\d+)\s*M\s*WID');

  static const _altitude =
      r'(GND|SFC|UNL|FL\s*\d+|\d+\s*FT(?:\s*(?:AGL|AMSL|MSL))?|'
      r'\d+\s*M(?:\s*(?:AGL|AMSL|MSL)))';
  static final _labelledLimits =
      RegExp(r'F\)\s*' + _altitude + r'\s*G\)\s*' + _altitude);
  static final _limits = RegExp(r'\b' + _altitude + r'\s*[/-]?\s*' + _altitude);

  static const _entities = {
    '&oacute;': 'ó', '&aacute;': 'á', '&eacute;': 'é', '&iacute;': 'í', //
    '&uacute;': 'ú', '&ntilde;': 'ñ', '&Oacute;': 'Ó', '&Aacute;': 'Á',
    '&Eacute;': 'É', '&Iacute;': 'Í', '&Uacute;': 'Ú', '&Ntilde;': 'Ñ',
    '&nbsp;': ' ', '&quot;': '"', '&#39;': "'", '&lt;': '<', '&gt;': '>',
    '&amp;': '&',
  };

  static NotamParseResult parse(String html) {
    final zones = <ZoneData>[];
    final withoutArea = <String>[];
    for (final row in _row.allMatches(html)) {
      final paragraphs = [
        for (final match in _paragraph.allMatches(row[0]!)) _text(match[1]!),
      ];
      final number = paragraphs.firstOrNull;
      if (number == null || !RegExp(r'^[A-Z]\d+/\d+').hasMatch(number)) {
        continue;
      }
      final zone = _zone(number, paragraphs);
      if (zone == null) {
        withoutArea.add(number);
      } else {
        zones.add(zone);
      }
    }
    return (zones: zones, withoutArea: withoutArea);
  }

  static ZoneData? _zone(String number, List<String> paragraphs) {
    final body = paragraphs.lastWhere(
      (p) => !p.startsWith('Desde:') && !p.startsWith('Hasta:'),
    );
    final [english, ...rest] = body.split(_spanishText);
    final text = english.trim().toUpperCase();
    final points = [
      for (final m in _position.allMatches(text))
        [_degrees(m, 4), _degrees(m, 1)],
    ];
    if (points.isEmpty) return null;

    final radius = switch (_radius.firstMatch(text)) {
      final m? => double.parse(m[1]!.replaceFirst(',', '.')) *
          switch (m[2]) { 'NM' => 1852, 'KM' => 1000, _ => 1 },
      null => null,
    };
    final width = switch (_width.firstMatch(text)) {
      final m? => double.parse(m[1]!),
      null => null,
    };
    final ZoneBoundary? boundary;
    if (width != null && points.length > 1) {
      boundary = OutlineBuffer.alongLine(points, width / 2);
    } else if (radius != null && points.length == 1) {
      boundary = null;
    } else if (radius != null) {
      boundary = OutlineBuffer.around(
        [
          for (final point in points) [point],
        ],
        radius,
      );
    } else if (points.length > 2) {
      boundary = [
        [points],
      ];
    } else {
      return null;
    }
    final bounds = boundary == null
        ? (center: Geo.round(points.single), radiusMeters: radius!)
        : Geo.boundingCircle(
            [for (final polygon in boundary) ...polygon.first],
          );

    final limits = _labelledLimits.firstMatch(text) ?? _limits.firstMatch(text);
    final lower = limits == null ? null : _limit(limits[1]!);
    final upper = limits == null ? null : _limit(limits[2]!);
    final spanish = rest.join(' ').trim();
    return ZoneData(
      id: 'notam_${number.replaceAll(RegExp('[^A-Za-z0-9]'), '_')}',
      name: 'NOTAM $number',
      categoryId: 'restricted',
      latitude: bounds.center[1],
      longitude: bounds.center[0],
      radiusMeters: bounds.radiusMeters,
      boundary: boundary,
      allowedPermissionIds: ZonePermissionIds.siteClearanceOnly,
      details: 'Aviso temporal (NOTAM). Coordiná con el control de tránsito '
          'aéreo antes de volar acá. Texto: '
          '${spanish.isEmpty ? english.trim() : spanish} Fuente: ANAC.',
      lowerLimitMetersAgl: lower?.agl,
      lowerLimitMetersMsl: lower?.msl,
      upperLimitMetersAgl: upper?.agl,
      upperLimitMetersMsl: upper?.msl,
      activeFrom: _time(paragraphs, 'Desde:'),
      activeTo: _time(paragraphs, 'Hasta:'),
    );
  }

  static double _degrees(RegExpMatch match, int group) {
    double number(int i) => double.parse(match[group + i]!);
    return -(number(0) + number(1) / 60 + number(2) / 3600);
  }

  /// Metres above ground or above sea level. Flight levels and heights without
  /// a reference count from sea level; ground and unlimited need no number.
  static ({double? agl, double? msl}) _limit(String text) {
    final value = text.replaceAll(' ', '');
    final number = RegExp(r'\d+').firstMatch(value);
    if (number == null) return (agl: null, msl: null);
    final meters = int.parse(number[0]!) *
        (value.startsWith('FL')
            ? 100 * _metersPerFoot
            : value.contains('FT')
                ? _metersPerFoot
                : 1.0);
    return value.endsWith('AGL')
        ? (agl: meters, msl: null)
        : (agl: null, msl: meters);
  }

  static DateTime? _time(List<String> paragraphs, String label) {
    for (final paragraph in paragraphs) {
      if (!paragraph.startsWith(label)) continue;
      final value = paragraph.substring(label.length).trim();
      return DateTime.tryParse('${value.replaceFirst(' ', 'T')}Z');
    }
    return null;
  }

  static String _text(String html) {
    var text = html.replaceAll(_tag, ' ');
    for (final MapEntry(key: entity, value: character) in _entities.entries) {
      text = text.replaceAll(entity, character);
    }
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
