import 'package:flutter/material.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/station_model.dart';

/// CONVERT ROUTE TYPE
TransitType convertRouteType(
  int routeType,
) {

  switch (routeType) {

    case 0:
      return TransitType.monorail;

    case 1:
      return TransitType.lrt;

    case 2:
      return TransitType.mrt;

    case 3:
      return TransitType.bus;

    case 4:
      return TransitType.ktm;

    default:
      return TransitType.bus;
  }
}

/// ICONS
IconData getIconForType(
  TransitType type,
) {

  switch (type) {

    case TransitType.bus:
      return Icons.directions_bus;

    case TransitType.mrt:
      return Icons.subway;

    case TransitType.ktm:
      return Icons.train;

    case TransitType.lrt:
      return Icons.tram;

    case TransitType.monorail:
      return Icons.train;

    case TransitType.erl:
      return Icons.directions_railway;

    case TransitType.walk:
      return Icons.directions_walk;
  }
}

/// MARKER COLORS
double getMarkerColor(
  TransitType type,
) {

  switch (type) {

    case TransitType.bus:
      return BitmapDescriptor.hueRed;

    case TransitType.mrt:
      return BitmapDescriptor.hueGreen;

    case TransitType.ktm:
      return BitmapDescriptor.hueOrange;

    case TransitType.lrt:
      return BitmapDescriptor.hueBlue;

    case TransitType.monorail:
      return BitmapDescriptor.hueViolet;

    case TransitType.erl:
      return BitmapDescriptor.hueCyan;

    case TransitType.walk:
      return BitmapDescriptor.hueViolet;
  }
}

/// NEARBY MARKERS
Set<Marker> buildMarkers(

  List<Station> stations, {

  required Function(Station)
      onMarkerTap,
}) {

  return stations.map<Marker>((
    station,
  ) {

    return Marker(

      markerId: MarkerId(station.stopId),

      position: LatLng(
        station.latitude,
        station.longitude,
      ),

      infoWindow: InfoWindow(

        title:station.stopName,
      ),

      onTap: () {
        onMarkerTap(
          station,
        );
      },

      icon:
          BitmapDescriptor.defaultMarkerWithHue(
        getMarkerColor(
          convertRouteType(
            station.routeType,
          ),
        ),
      ),
    );
  }).toSet();
}

/// FROM / TO MARKERS
Set<Marker> buildRouteMarkers({

  Station? fromStation,
  Station? toStation,
}) {

  final markers = <Marker>{};

  // FROM
  if (fromStation != null) {

    markers.add(

      Marker(

        markerId:
            const MarkerId(
          'from_station',
        ),

        position: LatLng(

          fromStation.latitude,

          fromStation.longitude,
        ),

        infoWindow: InfoWindow(

          title:
              fromStation.stopName,
        ),

        icon:
            BitmapDescriptor
                .defaultMarkerWithHue(

          BitmapDescriptor
              .hueGreen,
        ),
      ),
    );
  }

  // TO
  if (toStation != null) {

    markers.add(

      Marker(

        markerId:
            const MarkerId(
          'to_station',
        ),

        position: LatLng(

          toStation.latitude,

          toStation.longitude,
        ),

        infoWindow: InfoWindow(

          title:
              toStation.stopName,
        ),

        icon:
            BitmapDescriptor
                .defaultMarkerWithHue(

          BitmapDescriptor
              .hueRed,
        ),
      ),
    );
  }

  return markers;
}

/// JOURNEY MARKERS
Set<Marker> buildJourneyMarkers(
  List<Station> stations,
) {

  return stations.map((station) {

    return Marker(

      markerId: MarkerId(
        'journey_${station.stopId}',
      ),

      position: LatLng(

        station.latitude,

        station.longitude,
      ),

      infoWindow: InfoWindow(

        title:
            station.stopName,
      ),

      icon:
          station.isInterchange ? BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure
          )

          :BitmapDescriptor.defaultMarker
    );
  }).toSet();
}