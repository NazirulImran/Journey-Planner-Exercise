import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/station_model.dart';
import '../config/api_config.dart';

class NearbyService {

  final Map<String, String> headers = {
    'X-User-Role': 'guest'
  };

  Future<List<Station>> fetchNearbyStations({
    required double latitude,
    required double longitude,
    int radius = 800,
  }) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}/nearme/gtfs/stops/v31?',
    ).replace(
      queryParameters: {
        'agency': 'rapidkl',
        'lat': latitude.toString(),
        'lon': longitude.toString(),
        'radius': radius.toString(),
      },
    );

    final response = await http.get(
      url,
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final busStops = data['data']['bus'];
      final railStops = data['data']['rail'];

      List<Station> stations = [];

      for (var stationJson in busStops) {
        stations.add(
          Station.fromNearbyJson(stationJson),
        );
      }

      for (var stationJson in railStops) {
        stations.add(
          Station.fromNearbyJson(stationJson),
        );
      }

      return stations;
    } else {
      throw Exception('Failed to load nearby stations');
    }
  }

}