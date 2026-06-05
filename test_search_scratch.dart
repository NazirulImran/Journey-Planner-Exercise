import 'dart:convert';
import 'package:http/http.dart' as http;

Future<void> testQuery(String query) async {
  print("\n--- Running test for query: '$query' ---");
  final url = Uri.parse(
    'https://pulse-api-stg.myrapid.com.my/cr/api/geocode/v32',
  ).replace(
    queryParameters: {
      'query': query,
      'scope': 'rapidkl',
      'agency': 'rapidkl',
      'source': 'pulse',
    },
  );

  final response = await http.get(url, headers: {'X-User-Role': 'guest'});
  print("Response status: ${response.statusCode}");
  
  try {
    final data = json.decode(response.body);
    final stops = data['stops'] ?? [];
    print("Found ${stops.length} stops.");
  } catch (e, stack) {
    print("Error during parsing: $e");
  }
}

void main() async {
  await testQuery('k');
  await testQuery('kl');
  await testQuery('');
}
