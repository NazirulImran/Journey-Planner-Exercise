import 'package:flutter/material.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapWidget extends StatelessWidget {

  final CameraPosition initialCameraPosition;
  final Set<Marker> markers;
  final Set<Polyline> polylines;
  final bool myLocationEnabled;
  final bool zoomControlsEnabled;

  //Google Map Widget
  final Function(
    CameraPosition position,
  ) onCameraMove;

  final Function(
    LatLng position,
  ) onTap;

  final Function(
    GoogleMapController controller,
  ) onMapCreated;

  const MapWidget({
    super.key,
    required this.initialCameraPosition,
    required this.markers,
    required this.polylines,
    required this.myLocationEnabled,
    required this.zoomControlsEnabled,
    required this.onCameraMove,
    required this.onTap,
    required this.onMapCreated,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return GoogleMap(
      initialCameraPosition: initialCameraPosition,
      markers: markers,
      polylines: polylines,
      myLocationEnabled: myLocationEnabled,
      zoomControlsEnabled: zoomControlsEnabled,
      onCameraMove: onCameraMove,
      onTap: onTap,
      onMapCreated: onMapCreated,
    );
  }
}
