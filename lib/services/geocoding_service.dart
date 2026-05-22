import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/location_model.dart';

class GeocodingService {
  final String apiKey = "AIzaSyBFHw6UNsawToMEbS-YftNvG2sIvZq7rCA";

  Future<LocationModel?> getCoordinates(String address) async {
    final url =
        "https://maps.googleapis.com/maps/api/geocode/json"
        "?address=${Uri.encodeComponent(address)}"
        "&key=$apiKey";

    final response = await http.get(Uri.parse(url));
    final data = jsonDecode(response.body);

    if (data["status"] != "OK") return null;

    final loc = data["results"][0]["geometry"]["location"];

    return LocationModel(
      latitude: loc["lat"],
      longitude: loc["lng"],
    );
  }
}