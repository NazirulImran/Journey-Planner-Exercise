import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'nearby_service.dart';
import 'search_service.dart';
import 'journey_service.dart';
import '../models/station_model.dart';
import '../models/route_leg_model.dart';
import '../models/journey_option_model.dart';

class ApiService {
  Map<String, String> headers = {
    'X-User-Role': 'guest',
  };

  final NearbyService _nearbyService = NearbyService();
  final SearchService _searchService = SearchService();
  final JourneyService _journeyService = JourneyService();

  //nearby api
  Future<List<Station>> fetchNearbyStations(
      {required double latitude, required double longitude, int radius = 800}) {
    return _nearbyService.fetchNearbyStations(
        latitude: latitude, longitude: longitude, radius: radius);
  }

  //search api
  Future<List<Station>> searchStations(String query) {
    return _searchService.searchStations(query);
  }

  //route polyline
  Future<List<LatLng>> fetchJourneyRoute({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    required String departureDateTime,
  }) {
    return _journeyService.fetchJourneyRoute(
        fromLat: fromLat,
        fromLng: fromLng,
        toLat: toLat,
        toLng: toLng,
        departureDateTime: departureDateTime);
  }

  //route stations
  Future<List<Station>> fetchJourneyStations({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) {
    return _journeyService.fetchJourneyStations(
        fromLat: fromLat, fromLng: fromLng, toLat: toLat, toLng: toLng);
  }

  Future<List<RouteLeg>> fetchJourneyLegs({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    required String departureDateTime,
  }) {
    return _journeyService.fetchJourneyLegs(
      fromLat: fromLat,
      fromLng: fromLng,
      toLat: toLat,
      toLng: toLng,
      departureDateTime: departureDateTime,
    );
  }

  Future<List<JourneyOption>> fetchJourneyOptions({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    required String departureDateTime
  }) {
    return _journeyService.fetchJourneyOptions(
      fromLat: fromLat, 
      fromLng: fromLng, 
      toLat: toLat, 
      toLng: toLng, 
      departureDateTime: departureDateTime
      );
  }
}
