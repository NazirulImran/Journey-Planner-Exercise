import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class RouteLeg {

  final String lineName;
  final String routeId;
  final int routeType;
  final String legType;
  final List<LatLng> points;
  final Color color;
  final List<dynamic> steps;

  RouteLeg({
    required this.lineName,
    required this.routeId,
    required this.routeType,
    required this.legType,
    required this.points,
    required this.color,
    required this.steps,
  });

  bool get isWalking => legType == 'pedestrain' || legType == 'walking';
}