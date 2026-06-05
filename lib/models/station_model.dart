import 'package:google_maps_flutter/google_maps_flutter.dart';

enum TransitType {
  bus,
  lrt,
  ktm,
  mrt,
  monorail,
  erl,
  walk,
}

class Station {
  final String stopId;
  final String stopName;
  final double latitude;
  final double longitude;
  final String routeName;
  final int routeType;
  final bool isInterchange;

  Station({
    required this.stopId,
    required this.stopName,
    required this.latitude,
    required this.longitude,
    required this.routeName,
    required this.routeType,
    this.isInterchange = false
  });

  LatLng get latLng => LatLng(latitude, longitude);

  //nearby api
  factory Station.fromNearbyJson(
    Map<String, dynamic> json,
  ) {

    final coordinates = json['geometry']['coordinates'];

    return Station(

      stopId: json['stop_id'] ?? '',
      stopName: json['stop_name'] ?? '',
      latitude: coordinates[1],
      longitude: coordinates[0],
      routeName: '',
      routeType: 0,

    );
  }

  //journey planner api
  factory Station.fromJourneyJson({
    required Map<String, dynamic> stepJson,
    required Map<String, dynamic> routeDetails,
  }) {
    final coordinates = stepJson['geometry']['coordinates'];
    return Station(
      stopId: stepJson['stop_id'] ?? '',
      stopName: stepJson['stop_name'] ?? '',
      latitude: coordinates[1],
      longitude: coordinates[0],
      routeName: routeDetails['route_long_name'] ?? '',
      routeType: int.tryParse(routeDetails['route_type'].toString(),) ?? 0,
    );
  }

  //search api
  factory Station.fromSearchJson(
    Map<String, dynamic> json
  ){
    final coordinates = json['geometry']['coordinates'];
    return Station(
      stopId: json['poi_id'] ?? '',
      stopName: json['poiname'] ?? '',
      latitude: coordinates[1],
      longitude: coordinates[0],
      routeName: json['category'] ?? '',
      routeType: _convertSearchType(json['type']),
    );
  }

  static int _convertSearchType(
    String? type
  ){
    switch (type) {

      case 'KJ':
        return 1;

      case 'Mr':
        return 2;

      case 'PYL':
        return 2;

      case 'AG':
        return 3;

      default:
        return 0;

    }
  }

  String get transitLabel {
    switch (routeType) {

      case 1:
        return 'LRT';

      case 2:
        return 'MRT';

      case 3:
        return 'Monorail';

      case 4:
        return 'Bus';

      case 5:
        return 'KTM';

      default:
        return 'Transit';

    }
  }
}
