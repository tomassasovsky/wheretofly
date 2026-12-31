import 'dart:convert';

import 'package:zones_api_client/src/models/zone_data.dart';

/// Reads and writes the zone feed, a GeoJSON `FeatureCollection`.
///
/// Every feature this writes is a `Point` at the centre of the zone's bounding
/// circle. The exact outline, when there is one, goes in the `boundary`
/// property as `MultiPolygon` coordinates. App versions that only understand
/// circles keep working: they draw the bounding circle, which covers the whole
/// zone. A `Polygon` or `MultiPolygon` geometry is also accepted when reading.
///
/// All coordinates are `[longitude, latitude]`.
abstract final class ZoneGeoJson {
  /// Builds the GeoJSON feature for [zone].
  static Map<String, Object?> encodeFeature(ZoneData zone) => {
        'type': 'Feature',
        'properties': {
          'id': zone.id,
          'name': zone.name,
          'categoryId': zone.categoryId,
          'radiusMeters': zone.radiusMeters,
          'allowedPermissionIds': zone.allowedPermissionIds.toList(),
          'details': zone.details,
          if (zone.lowerLimitMetersAgl != null)
            'lowerLimitMetersAgl': zone.lowerLimitMetersAgl,
          if (zone.upperLimitMetersAgl != null)
            'upperLimitMetersAgl': zone.upperLimitMetersAgl,
          if (zone.lowerLimitMetersMsl != null)
            'lowerLimitMetersMsl': zone.lowerLimitMetersMsl,
          if (zone.upperLimitMetersMsl != null)
            'upperLimitMetersMsl': zone.upperLimitMetersMsl,
          if (zone.boundary != null) 'boundary': zone.boundary,
        },
        'geometry': {
          'type': 'Point',
          'coordinates': [zone.longitude, zone.latitude],
        },
      };

  /// Builds a feed body. [dataUpdatedAt] is when the zones were last checked
  /// against their sources.
  static String encode(
    Iterable<ZoneData> zones, {
    required DateTime dataUpdatedAt,
  }) =>
      jsonEncode({
        'type': 'FeatureCollection',
        'name': 'argentina_drone_zones',
        'dataUpdatedAt': dataUpdatedAt.toUtc().toIso8601String(),
        'features': zones.map(encodeFeature).toList(),
      });

  /// Parses a feed body.
  ///
  /// Throws a [FormatException] when [body] is not a feature collection or has
  /// no zones.
  static List<ZoneData> decode(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('expected a GeoJSON object');
    }
    final features = decoded['features'];
    if (features is! List) {
      throw const FormatException('missing features array');
    }
    final zones = [
      for (final feature in features.whereType<Map<String, dynamic>>())
        if (_decodeFeature(feature) case final zone?) zone,
    ];
    if (zones.isEmpty) throw const FormatException('no zones in feed');
    return zones;
  }

  static ZoneData? _decodeFeature(Map<String, dynamic> feature) {
    final props = feature['properties'];
    final geometry = feature['geometry'];
    if (props is! Map<String, dynamic> || geometry is! Map<String, dynamic>) {
      return null;
    }

    final boundary = _boundary(props, geometry);
    final center = _center(props, geometry, boundary);
    if (center == null) return null;
    final (lat, lon) = center;

    return ZoneData(
      id: (props['id'] ?? feature['id'] ?? '').toString(),
      name: (props['name'] ?? '').toString(),
      categoryId: (props['categoryId'] ?? 'restricted').toString(),
      latitude: lat,
      longitude: lon,
      radiusMeters: _optionalDouble(props['radiusMeters']) ?? 3000,
      boundary: boundary,
      allowedPermissionIds: {
        for (final id in (props['allowedPermissionIds'] as List?) ?? const [])
          id.toString(),
      },
      details: (props['details'] ?? '').toString(),
      lowerLimitMetersAgl: _optionalDouble(props['lowerLimitMetersAgl']),
      upperLimitMetersAgl: _optionalDouble(props['upperLimitMetersAgl']),
      lowerLimitMetersMsl: _optionalDouble(props['lowerLimitMetersMsl']),
      upperLimitMetersMsl: _optionalDouble(props['upperLimitMetersMsl']),
    );
  }

  static ZoneBoundary? _boundary(
    Map<String, dynamic> props,
    Map<String, dynamic> geometry,
  ) {
    final polygons = switch (geometry['type']) {
      'MultiPolygon' => geometry['coordinates'],
      'Polygon' => [geometry['coordinates']],
      _ => props['boundary'],
    };
    if (polygons is! List || polygons.isEmpty) return null;
    return [
      for (final polygon in polygons)
        [
          for (final ring in polygon as List)
            [
              for (final point in ring as List)
                [
                  ((point as List)[0] as num).toDouble(),
                  (point[1] as num).toDouble(),
                ],
            ],
        ],
    ];
  }

  /// Centre of the bounding circle as `(lat, lon)`: explicit properties first,
  /// then a point geometry, then the mean of the first outer ring.
  static (double, double)? _center(
    Map<String, dynamic> props,
    Map<String, dynamic> geometry,
    ZoneBoundary? boundary,
  ) {
    final lat = _optionalDouble(props['latitude']);
    final lon = _optionalDouble(props['longitude']);
    if (lat != null && lon != null) return (lat, lon);

    final coordinates = geometry['coordinates'];
    if (geometry['type'] == 'Point' &&
        coordinates is List &&
        coordinates.length >= 2) {
      return (
        (coordinates[1] as num).toDouble(),
        (coordinates[0] as num).toDouble(),
      );
    }

    final ring = boundary?.firstOrNull?.firstOrNull;
    if (ring == null || ring.isEmpty) return null;
    return (
      ring.map((p) => p[1]).reduce((a, b) => a + b) / ring.length,
      ring.map((p) => p[0]).reduce((a, b) => a + b) / ring.length,
    );
  }

  static double? _optionalDouble(Object? value) => (value as num?)?.toDouble();
}
