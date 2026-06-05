import 'package:google_maps_flutter/google_maps_flutter.dart';

class JourneyStation {

  final String stopId;
  final String stopName;
  final LatLng position;
  final bool isInterchange;

  JourneyStation ({
    required this.stopId,
    required this.stopName,
    required this.position,
    this.isInterchange = false,
  });
}