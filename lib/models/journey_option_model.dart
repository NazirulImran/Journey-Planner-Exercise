import 'route_leg_model.dart';
import 'station_model.dart';

class JourneyOption {
  
  final int routeIndex;
  final List<RouteLeg> legs;
  final List<Station> stations;
  final String duration;
  final String fare;

  JourneyOption({
    required this.routeIndex,
    required this.legs,
    required this.stations,
    required this.duration,
    required this.fare
  });
}