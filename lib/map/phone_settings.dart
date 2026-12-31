import 'package:geolocator/geolocator.dart';
import 'package:location_repository/location_repository.dart';

/// Opens the phone settings that fix [failure].
Future<void> openPhoneSettingsFor(LocationFailure failure) async {
  if (failure == LocationFailure.serviceDisabled) {
    await Geolocator.openLocationSettings();
  } else {
    await Geolocator.openAppSettings();
  }
}
