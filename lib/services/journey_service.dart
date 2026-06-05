import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/station_model.dart';
import '../models/journey_option_model.dart';
import '../config/api_config.dart';
import '../models/route_leg_model.dart';
import '../helpers/polyline_helper.dart';
import 'package:flutter/material.dart';

class JourneyService {

  final Map<String, String> headers = {
    'X-User-Role': 'guest'
  };

  Future<List<Station>> fetchJourneyStations({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) 
  
  async {

    final url = Uri.parse('${ApiConfig.baseUrl}/api/journey-planner/v31?',
    ).replace(
      queryParameters: {

        'agency': 'rapidkl',
        'flng': fromLng.toString(),
        'flat': fromLat.toString(),
        'tlng': toLng.toString(),
        'tlat': toLat.toString(),
        'start_id': '',
        'departure_datetime': '2026-04-29T14:52:31',
        'rail': 'true',
        'bus': 'true',
        'ktm': 'true',
        'erl': 'true',
      },
    );

    final response = await http.get(
      url, 
      headers: headers,
    );

    if (response.statusCode == 200) {

      final data = jsonDecode(response.body);
      final routes = data['routes'] ?? [];
      List<Station> stations = [];

      final firstRoute = routes.first;
      final legs = firstRoute['legs'] ?? [];
      
        for (var leg in legs){

          final steps = leg['steps'] ?? [];

          print('STEP DATA:');
          print(steps);
          print('================');

          for (var step in steps) {

            print("STEP:");
            print(step);

              final geometry =
                  step['geometry'];

              if (geometry == null) {
                continue;
              }

              final coordinates =
                  geometry['coordinates'];

              if (coordinates == null ||
                  coordinates.length < 2) {
                continue;
              }

              final lng =
                  coordinates[0];

              final lat =
                  coordinates[1];

              final stopName = step['stop_name'] ?? 'Unknown Station';

              final stopId = step['stop_id'] ?? stopName;

              final routeDetails = leg['route_details'];

              if (routeDetails == null) continue;

              stations.add(
                Station(
                  stopId: stopId,
                  stopName: stopName,
                  latitude: lat.toDouble(),
                  longitude: lng.toDouble(),
                  routeType: int.tryParse(routeDetails['route_type'].toString()) ?? 0,
                  routeName: routeDetails['route_long_name'] ?? '',
                ),
              );
          }
      }

      final uniqueStations = <String, Station>{};

      for (var station in stations){
        uniqueStations[station.stopName] = station;
      }

      stations = uniqueStations.values.toList();

      print('FINAL STATIONS: ${stations.length}');

      return stations;

    } else {
      throw Exception('Failed to load stations',);
    }
  }

  Future<List<LatLng>> fetchJourneyRoute({

    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    required String departureDateTime,

  }) async {
    
    final url = Uri.parse(
      '${ApiConfig.baseUrl}/api/journey-planner/v31?',
    ).replace(
      queryParameters: {
        'agency': 'rapidkl',
        'flat': fromLat.toString(),
        'flng': fromLng.toString(),
        'tlat': toLat.toString(),
        'tlng': toLng.toString(),
        'departure_datetime': departureDateTime,
        'rail': 'true',
        'bus': 'true',
        'ktm': 'true',
        'erl': 'true',
      },
    );

    final response = await http.get(
      url,
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final routes = data['routes'] ?? [];
      
      if (routes.isEmpty){
        return [];
      }

      final firstRoute = routes.first;
      final legs = firstRoute['legs'] ?? [];

      List<LatLng> routePoints = [];

      for (var leg in legs){

         print('LEG DATA:');
        print(leg);
        print('----------------');

        final geometry = leg['geometry'];
        if (geometry == null) {
          continue;
        }

        print('GEOMETRY:');
        print(geometry);

        final coordinates = geometry['coordinates'];
        if (coordinates == null){
          continue;
        }

        for (var coord in coordinates) {
          routePoints.add(
            LatLng(
              coord[1],
              coord[0],
            ),
          );
        }

      }

      print('Total Points: ${routePoints.length}');
      return routePoints;
    } else {
      throw Exception('Failed to load route');
    }
  }

  Future<List<RouteLeg>> fetchJourneyLegs({

    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    required String departureDateTime,

  }) async {

    final url = Uri.parse('${ApiConfig.baseUrl}/api/journey-planner/v31?').replace(

      queryParameters: {

      'agency': 'rapidkl',

      'flat': fromLat.toString(),
      'flng': fromLng.toString(),

      'tlat': toLat.toString(),
      'tlng': toLng.toString(),

      'departure_datetime': departureDateTime,

      'rail': 'true',
      'bus': 'true',
      'ktm': 'true',
      'erl': 'true',
    },
    );

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {

      final data = jsonDecode(response.body);
      final routes = data['routes'] ?? [];

      if (routes.isEmpty){
        return[];
      }

      final firstRoute = routes.first;
      final legs = firstRoute['legs'] ?? [];

      List<RouteLeg> routeLegs = [];

      for (int i = 0; i < legs.length; i++) {
        final leg = legs[i];

        final geometry = leg['geometry'];
        if (geometry == null) continue;

        final coordinates = geometry['coordinates'];
        if (coordinates == null) continue;

        List<LatLng> points = [];

        for (var coord in coordinates) {
          points.add(
            LatLng(
              coord[1].toDouble(),
              coord[0].toDouble(),
            ),
          );
        }

        final legType = leg['type'] ?? '';

        final routeDetails = leg['route_details'];

        String lineName = 'Walking';
        String routeId = 'walking_$i';
        int routeType = -1;
        Color color = getWalkingColor();
        List<dynamic> steps = leg['steps'] ?? [];

        if (routeDetails != null) {
          lineName = routeDetails['route_long_name'] ?? 'Unknown Line';
          routeId = routeDetails['route_id'] ?? 'route_$i';
          routeType = int.tryParse(routeDetails['route_type'].toString()) ?? 0;

          final routeColor = routeDetails['route_color'];
          color = colorFromHex(routeColor);
        }

        routeLegs.add(
          RouteLeg(
            lineName: lineName,
            routeId: '${routeId}_$i',
            routeType: routeType,
            legType: legType,
            points: points,
            color: color,
            steps: steps,
          ),
        );
      }

      print('TOTAL LEGS: ${routeLegs.length}');

      return routeLegs;
    } else {
      throw Exception('Failed to load route legs');
    }
  }

  Future<List<JourneyOption>> fetchJourneyOptions({

    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    required String departureDateTime
  }) async {

    final url = Uri.parse(
      '${ApiConfig.baseUrl}/api/journey-planner/v31?'
    ).replace(queryParameters: {
      'agency': 'rapidkl',

      'flat': fromLat.toString(),
      'flng': fromLng.toString(),

      'tlat': toLat.toString(),
      'tlng': toLng.toString(),

      'departure_datetime': departureDateTime,

      'rail': 'true',
      'bus': 'true',
      'ktm': 'true',
      'erl': 'true',
    });

    final response = await http.get(url,headers: headers);

    if (response.statusCode != 200){
      throw Exception('Failed to load journey options');
    }

    final data = jsonDecode(response.body);
    final routes = data['routes'] ?? [];

    if (routes.isEmpty){
      return[];
    }

    List<JourneyOption> options = [];

    for (
      int routeIndex = 0;
      routeIndex < routes.length;
      routeIndex++
    ) {
      final route = routes[routeIndex];
      final legs = route['legs'] ?? [];
      List<RouteLeg> routeLegs = [];
      List<Station> routeStations = [];

      for (int i = 0; i < legs.length; i++){

        final leg = legs[i];

        final geometry = leg['geometry'];
        if (geometry == null) continue;

        final coordinates = geometry['coordinates'];
        if (coordinates == null) continue;

        List<LatLng> points = [];

        for (var coord in coordinates){
          points.add(LatLng(
            coord[1].toDouble(),
            coord[0].toDouble(),
          ));
        }

        final legType = leg['type'] ?? '';

        final routeDetails = leg['route_details'];

        String lineName = 'Walking';
        String routeId = 'walking_$i';
        int routeType = -1;

        Color color = getWalkingColor();

        List<dynamic> steps = leg['steps'] ?? [];

        if (routeDetails != null){

          lineName = routeDetails['route_long_name'] ?? 'Unknown Line';
          routeId = routeDetails['route_id'] ?? 'route_$i';
          routeType = int.tryParse(routeDetails['route_type'].toString()) ?? 0;

          final routeColor = routeDetails['route_color'];
          color = colorFromHex(routeColor);
        }

        routeLegs.add(
          RouteLeg(
            lineName: lineName,
            routeId: routeId,
            routeType: routeType,
            legType: legType,
            points: points,
            color: color,
            steps: steps,
          ),
        );
      }

      //Build Stations
      for (var leg in legs){

        final steps = leg['steps'] ?? [];
        for (var step in steps){
          final geometry = step['geometry'];
          if (geometry == null){
            continue;
          }

          final coordinates = geometry['coordinates'];
          if (coordinates == null || coordinates.length < 2){
            continue;
          }

          final lng = coordinates[0];
          final lat = coordinates[1];

          final stopName = step['stop_name'] ?? 'Unknown Station';
          final stopId = step['stop_id'] ?? stopName;

          final routeDetails = leg['route_details'];
          if (routeDetails == null){
            continue;
          }

          routeStations.add(
            Station(
              stopId: stopId,
              stopName: stopName,
              latitude: lat.toDouble(),
              longitude: lng.toDouble(),
              routeType: int.tryParse(routeDetails['route_type'].toString()) ?? 0,
              routeName: routeDetails['route_long_name'] ?? '',
            )
          );
        }
      }

      //remove duplicates
      final uniqueStations = <String, Station>{};
      for (var station in routeStations){
        uniqueStations[station.stopName] = station;
      }

      routeStations = uniqueStations.values.toList();

      //create option
      final fareData = route['alt_fare_price'];
      final fare = fareData?['adult']?.toString() ?? '0';

      final duration = route['total_duration']?.toString() ?? '0';

      options.add(
        JourneyOption(
          routeIndex: routeIndex, 
          legs: routeLegs, 
          stations: routeStations, 
          duration: duration, 
          fare: fare
        )
      );
    }

    print('TOTAL ROUTE OPTIONS: ${options.length}');

    return options;
  }

}