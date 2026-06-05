import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'station_model.dart';

class RouteSegment {

  final List<LatLng> points;
  final TransitType transitType;
  final String routeName;

  RouteSegment({

    required this.points,
    required this.transitType,
    required this.routeName,
  });
}