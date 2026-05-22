import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/route_model.dart';
import '../models/travel_model.dart';

class PolylineService {
  final String apiKey = "AIzaSyBFHw6UNsawToMEbS-YftNvG2sIvZq7rCA";

  TravelMode _convertMode(MyTravelMode mode) {
    switch (mode) {
      case MyTravelMode.driving:
        return TravelMode.driving;
      case MyTravelMode.walking:
        return TravelMode.walking;
      case MyTravelMode.bicycling:
        return TravelMode.bicycling;
    }
  }

  Future<RouteModel?> getRoute(
    LatLng start,
    LatLng end,
    MyTravelMode mode,
  ) async {
    final polylinePoints = PolylinePoints(apiKey: apiKey);

    final result = await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(start.latitude, start.longitude),
        destination: PointLatLng(end.latitude, end.longitude),
        mode: _convertMode(mode),
      ),
    );

    if (result.points.isEmpty) return null;

    return RouteModel(
      points: result.points
          .map((e) => LatLng(e.latitude, e.longitude))
          .toList(),
      distance: result.distanceTexts?.first ?? "",
      duration: result.durationTexts?.first ?? "",
    );
  }
}