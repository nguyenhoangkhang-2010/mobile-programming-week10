import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/travel_model.dart';
import '../models/location_model.dart';
import '../models/favorite_model.dart';
import '../services/geocoding_service.dart';
import '../services/location_service.dart';
import '../services/polyline_service.dart';
import '../services/favorite_db.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? controller;

  final startController = TextEditingController();
  final endController = TextEditingController();

  final geocoding = GeocodingService();
  final locationService = LocationService();
  final polylineService = PolylineService();
  final db = FavoriteDB();

  MyTravelMode mode = MyTravelMode.driving;

  Set<Marker> markers = {};
  Set<Polyline> polylines = {};

  String distance = "";
  String duration = "";

  @override
  void initState() {
    super.initState();
    getCurrentLocation();
  }

  Future<void> getCurrentLocation() async {
    LocationModel? loc = await locationService.getCurrentLocation();
    if (loc == null) return;

    final pos = LatLng(loc.latitude, loc.longitude);

    setState(() {
      markers.add(Marker(
        markerId: const MarkerId("current"),
        position: pos,
      ));
    });
  }

  Future<void> findRoute() async {
  print("CLICK FIND ROUTE");

  final startLoc = await geocoding.getCoordinates(startController.text);
  final endLoc = await geocoding.getCoordinates(endController.text);

  print("START: $startLoc");
  print("END: $endLoc");

  if (startLoc == null || endLoc == null) {
    print("GEOCODING FAILED");
    return;
  }

    final start = LatLng(startLoc.latitude, startLoc.longitude);
    final end = LatLng(endLoc.latitude, endLoc.longitude);

    print("REQUEST ROUTE...");
    final route = await polylineService.getRoute(start, end, mode);
    print("ROUTE: $route");

    if (route == null) {
      print("ROUTE NULL");
      return;
    }

    setState(() {
      distance = route.distance;
      duration = route.duration;

      markers = {
        Marker(markerId: const MarkerId("start"), position: start),
        Marker(markerId: const MarkerId("end"), position: end),
      };

      polylines = {
        Polyline(
          polylineId: const PolylineId("route"),
          points: route.points,
          width: 6,
        )
      };
    });
  }

  Future<void> saveFavorite() async {
    if (markers.length < 2) return;

    final f = FavoriteRoute(
      startName: startController.text,
      startLat: markers.first.position.latitude,
      startLng: markers.first.position.longitude,
      endName: endController.text,
      endLat: markers.last.position.latitude,
      endLng: markers.last.position.longitude,
      mode: mode.value,
      distance: distance,
      duration: duration,
      polyline: "",
    );

    await db.insert(f);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Saved")),
    );
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text("Map Route"),
      centerTitle: true,
      elevation: 0,
    ),

    body: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                blurRadius: 10,
                color: Colors.black12,
              )
            ],
          ),
          child: Column(
            children: [
              _buildInput(startController, "Điểm xuất phát"),
              const SizedBox(height: 10),
              _buildInput(endController, "Điểm đến"),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<MyTravelMode>(
                    value: mode,
                    isExpanded: true,
                    items: MyTravelMode.values.map((e) {
                      return DropdownMenuItem(
                        value: e,
                        child: Text(e.label),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => mode = v!),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildButton(
                      "Find Route",
                      Colors.blue,
                      findRoute,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildButton(
                      "Save",
                      Colors.green,
                      saveFavorite,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              if (distance.isNotEmpty || duration.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Distance: $distance",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Duration: $duration",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        Expanded(
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(10.8231, 106.6297),
                zoom: 13,
              ),
              markers: markers,
              polylines: polylines,
              onMapCreated: (c) => controller = c,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildInput(TextEditingController controller, String hint) {
  return TextField(
    controller: controller,
    decoration: InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.grey.shade100,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

Widget _buildButton(String text, Color color, VoidCallback onTap) {
  return ElevatedButton(
    onPressed: onTap,
    style: ElevatedButton.styleFrom(
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    child: Text(text),
  );
}
}