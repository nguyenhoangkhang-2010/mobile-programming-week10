import 'package:geolocator/geolocator.dart';
import '../models/location_model.dart';

class LocationService {
  Future<LocationModel?> getCurrentLocation() async {
    bool enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return null;

    LocationPermission permission =
        await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) return null;

    Position pos = await Geolocator.getCurrentPosition();

    return LocationModel(
      latitude: pos.latitude,
      longitude: pos.longitude,
    );
  }
}