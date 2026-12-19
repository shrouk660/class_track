import 'dart:async';

import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:geolocator/geolocator.dart';

abstract final class LocationService {
  static Future<Position> currentPosition() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        throw AuthException(StringsManager.errorLocationUnavailable);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw AuthException(StringsManager.errorLocationDenied);
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } on AuthException {
      rethrow;
    } on TimeoutException {
      throw AuthException(StringsManager.errorLocationTimeout);
    } catch (_) {
      throw AuthException(StringsManager.errorLocationUnavailable);
    }
  }
}