import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';

/// Readable zone names. ANAC's aerodrome list writes names as
/// `OPEN DOOR / LA SUPERBA - (HLS) - DRCE - PRIVADO NO CONTROLADO`, and the
/// AIP starts them with an abbreviation, as in `CTR Posadas`.
abstract final class ZoneNameDisplay {
  static const _lowercaseWords = {
    'a',
    'al',
    'de',
    'del',
    'el',
    'en',
    'la',
    'las',
    'los',
    'y',
  };

  /// Letters that stay in upper case although the rest of the name does not.
  static const _uppercaseWords = {
    'INTA',
    'YPF',
    'S.A.',
    'S.R.L.',
    'SA',
    'SRL',
    'I',
    'II',
    'III',
    'IV',
  };

  /// The codes in brackets and everything after them.
  static final _codes = RegExp(
    r'\s*[-–]?\s*\([A-Z0-9]{3}(\s*/\s*[A-Z0-9]{3,4})?\).*$',
    dotAll: true,
  );
  static final _dash = RegExp(r'\s+[-–]\s+');
  static final _facility = RegExp(
    '^(HELIPUERTO(S)?( ELEVADO| DE SUPERFICIE)?|HELIPLATAFORMA|'
    r'AERÓDROMO|AEROPUERTO)( |$)',
  );

  static bool _isMadhel(FlyZone zone) => zone.id.startsWith('madhel_');

  /// Whether the zone surrounds a heliport. The name does not always say it,
  /// but the details of ANAC's list do.
  static bool isHeliport(FlyZone zone) =>
      _isMadhel(zone) &&
      (zone.details.startsWith('Helipuerto') ||
          zone.details.startsWith('Cerca de un helipuerto'));

  /// Name to show for [zone], in the language of the app.
  static String label(AppLocalizations l10n, FlyZone zone) {
    if (_isMadhel(zone)) {
      final place = placeOf(zone.name);
      if (!isHeliport(zone) || place.toLowerCase().startsWith('helip')) {
        return place;
      }
      return l10n.zoneNameHeliport(place);
    }
    final name = zone.name.trim();
    if (name.isEmpty) return l10n.zoneNameUnnamed;
    final split = name.indexOf(' ');
    if (split < 0) return name;
    final rest = name.substring(split + 1).trim();
    return switch (name.substring(0, split)) {
      'CTR' => l10n.zoneNameCtr(rest),
      'TMA' => l10n.zoneNameTma(rest),
      'ATZ' => l10n.zoneNameAtz(rest),
      _ => name,
    };
  }

  /// Whether [label] leaves out part of the published name.
  static bool isShortened(AppLocalizations l10n, FlyZone zone) =>
      label(l10n, zone) != zone.name;

  /// The place in a name of ANAC's aerodrome list, in normal case: the
  /// facility followed by its city, or only the city.
  static String placeOf(String madhelName) {
    final cleaned = madhelName.replaceAll('\u{FEFF}', '').trim();
    final place = cleaned.replaceFirst(_codes, '').split(_dash).first.trim();
    if (place.isEmpty) return cleaned;

    final slash = place.indexOf('/');
    if (slash < 0) return _normalCase(place);
    final city = place.substring(0, slash).trim().replaceFirst(_facility, '');
    final facility = place.substring(slash + 1).trim();
    if (facility.isEmpty) return _normalCase(city);
    if (city.isEmpty) return _normalCase(facility);
    return '${_normalCase(facility)} (${_normalCase(city)})';
  }

  static String _normalCase(String value) {
    if (value != value.toUpperCase()) return value;
    final words = value.split(RegExp(r'\s+'));
    return [
      for (final (index, word) in words.indexed)
        if (_uppercaseWords.contains(word) || RegExp(r'\d').hasMatch(word))
          word
        else if (index > 0 && _lowercaseWords.contains(word.toLowerCase()))
          word.toLowerCase()
        else
          _capitalize(word.toLowerCase()),
    ].join(' ');
  }

  /// Uppercases each first letter, also after a point or a hyphen.
  static String _capitalize(String word) {
    return word.replaceAllMapped(
      RegExp(r"(^|[^\p{L}\p{N}'’])(\p{L})", unicode: true),
      (match) => '${match[1]}${match[2]!.toUpperCase()}',
    );
  }
}
