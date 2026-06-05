import 'package:flutter/material.dart';

import '../models/station_model.dart';

class SearchResultsWidget
    extends StatelessWidget {

  final List<Station> stations;

  final IconData Function(
    TransitType type,
  ) getIconForType;

  final TransitType Function(
    int routeType,
  ) convertRouteType;

  final Function(Station)
      onStationTap;

  const SearchResultsWidget({

    super.key,

    required this.stations,

    required this.getIconForType,

    required this.convertRouteType,

    required this.onStationTap,
  });

  @override
  Widget build(BuildContext context) {

    return Container(

      margin:
          const EdgeInsets.only(
        top: 8,
      ),

      constraints:
          const BoxConstraints(
        maxHeight: 250,
      ),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          12,
        ),
      ),

      child: ListView.builder(

        shrinkWrap: true,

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
                Text(
              station.stopName,
            ),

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