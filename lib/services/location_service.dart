import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<String> currentPlace() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw StateError('Location services are disabled.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw StateError('Location permission was denied.');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
    ).timeout(const Duration(seconds: 20));
    final placemarks = await Geocoding().placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    ).timeout(const Duration(seconds: 10));
    if (placemarks.isEmpty) {
      throw StateError('No place details were found for the current location.');
    }

    final place = placemarks.first;
    final candidates = [
      place.locality,
      place.subLocality,
      place.subAdministrativeArea,
      place.administrativeArea,
      place.country,
    ];
    for (final candidate in candidates) {
      final name = candidate?.trim();
      if (name != null && name.isNotEmpty) return name;
    }
    throw StateError('No place name was found for the current location.');
  }
}
