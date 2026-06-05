import 'package:google_maps_flutter/google_maps_flutter.dart';

void fitCameraToPoints(

  GoogleMapController?
      mapController,

  List<LatLng> points,
) {

  if (points.isEmpty) {
    return;
  }

  double minLat =
      points.first.latitude;

  double maxLat =
      points.first.latitude;

  double minLng =
      points.first.longitude;

  double maxLng =
      points.first.longitude;

  for (var point in points) {

    if (point.latitude <
        minLat) {

      minLat =
          point.latitude;
    }

    if (point.latitude >
        maxLat) {

      maxLat =
          point.latitude;
    }

    if (point.longitude <
        minLng) {

      minLng =
          point.longitude;
    }

    if (point.longitude >
        maxLng) {

      maxLng =
          point.longitude;
    }
  }

  mapController?.animateCamera(

    CameraUpdate
        .newLatLngBounds(

      LatLngBounds(

        southwest:
            LatLng(
          minLat,
          minLng,
        ),

        northeast:
            LatLng(
          maxLat,
          maxLng,
        ),
      ),

      80,
    ),
  );
}