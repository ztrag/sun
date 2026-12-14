import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationStore {
  static final LocationStore _instance = LocationStore._();

  factory LocationStore() => _instance;

  LocationStore._() {
    init();
  }

  ValueNotifier<Point<double>?> latLng = ValueNotifier(null);
  ValueNotifier<String> locationName = ValueNotifier('');

  void init() async {
    final prefs = await SharedPreferences.getInstance();
    final latitude = prefs.getDouble('latitude') ?? 45.532640840434176;
    final longitude = prefs.getDouble('longitude') ?? -122.70205453421634;
    latLng.value = Point(latitude, longitude);
    locationName.value = await _fetchLocationName();
  }

  Future<String> _fetchLocationName() async {
    return _getLocationName(latLng.value!.x, latLng.value!.y);
  }

  Future<void> setLatLng(double latitude, double longitude) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setDouble('latitude', latitude);
    prefs.setDouble('longitude', longitude);
    latLng.value = Point(latitude, longitude);
    locationName.value = '$latitude, $longitude';
    locationName.value = await _fetchLocationName();
  }

  Future<String> _getLocationName(double latitude, double longitude) async {
    final defaultName = '$latitude, $longitude';
    final geocoding = Geocoding();

    final placemarks = await geocoding.placemarkFromCoordinates(
      latitude,
      longitude,
    );

    for (final placemark in placemarks) {
      if (placemark.locality?.isNotEmpty ?? false) {
        return placemark.locality!;
      }
    }

    return defaultName;
  }
}
