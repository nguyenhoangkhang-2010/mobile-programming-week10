class FavoriteRoute {
  final int? id;

  final String startName;
  final double startLat;
  final double startLng;

  final String endName;
  final double endLat;
  final double endLng;

  final String mode;
  final String distance;
  final String duration;
  final String polyline;

  FavoriteRoute({
    this.id,
    required this.startName,
    required this.startLat,
    required this.startLng,
    required this.endName,
    required this.endLat,
    required this.endLng,
    required this.mode,
    required this.distance,
    required this.duration,
    required this.polyline,
  });
}