import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:geolocator/geolocator.dart';

Future<LatLng?> getCurrentLocation() async {
  bool serviceEnabled;

  LocationPermission permission;

  // CHECK LOCATION SERVICE
  serviceEnabled = await Geolocator.isLocationServiceEnabled();

  print(
    'SERVICE ENABLED: $serviceEnabled',
  );

  if (!serviceEnabled) {
    return null;
  }

  // CHECK PERMISSION
  permission = await Geolocator.checkPermission();

  print(
    'CURRENT PERMISSION: $permission',
  );

  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();

    print(
      'NEW PERMISSION: $permission',
    );

    if (permission == LocationPermission.denied) {
      return null;
    }
  }

  if (permission == LocationPermission.deniedForever) {
    return null;
  }

  // GET LOCATION
  Position position = await Geolocator.getCurrentPosition();

  print(
    'LAT: ${position.latitude}',
  );

  print(
    'LNG: ${position.longitude}',
  );

  return LatLng(
    position.latitude,
    position.longitude,
  );
}
