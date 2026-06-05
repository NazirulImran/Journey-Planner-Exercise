import 'package:flutter/material.dart';
import '../models/station_model.dart';

//show Nearby station list
class NearbyStationList extends StatelessWidget {

  final List<Station> stations;

  final IconData Function(
    TransitType type,
  ) getIconForType;

  final TransitType Function(
    int routeType,
  ) convertRouteType;

  final Function(Station)
      onStationTap;

  const NearbyStationList({
    super.key,
    required this.stations,
    required this.getIconForType,
    required this.convertRouteType,
    required this.onStationTap,
  });

  @override
  Widget build(BuildContext context) {

    return Container(

      height: 250,
      decoration:
          const BoxDecoration(

          color: Colors.white,

          borderRadius:
            BorderRadius.vertical(

          top: Radius.circular(20),
        ),
      ),

      child: ListView.builder(

        itemCount: stations.length,

        itemBuilder:
            (context, index) {

          final station =
              stations[index];

          return ListTile(

            leading: Icon(

              getIconForType(

                convertRouteType(
                  station.routeType,
                ),
              ),
            ),

            title:
                Text(station.stopName),

            subtitle:
                Text(
              station.transitLabel,
            ),

            onTap: () {

              onStationTap(
                station,
              );
            },
          );
        },
      ),
    );
  }
}