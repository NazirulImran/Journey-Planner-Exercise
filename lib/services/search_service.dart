import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/station_model.dart';
import '../config/api_config.dart';

class SearchService {

  final Map<String, String> headers = {
    'X-User-Role': 'guest'
  };

  Future<List<Station>> searchStations(
    String query,
  ) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}/api/geocode/v32',
    ).replace(
      queryParameters: {
        'query': query,
        'scope': 'rapidkl',
        'agency': 'rapidkl',
        'source': 'pulse',
      },
    );

    final response = await http.get(
      url, headers: headers
      );

      print(response.body);

      if (response.statusCode == 200){
        final data = json.decode(response.body);
        final stops = data['stops'] ?? [];

        List<Station>stations = [];

        for (var stop in stops){
          stations.add(
            Station.fromSearchJson(stop),
          );
        }

        return stations;
      } else {
        throw Exception('Failed to search stations');
      }
  }

}