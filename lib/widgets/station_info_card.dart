import 'package:flutter/material.dart';

import '../models/station_model.dart';

class StationInfoCard extends StatelessWidget {
  final Station station;
  final IconData icon;
  final String routeType;
  final VoidCallback onBackPressed;

  const StationInfoCard({
    super.key,
    required this.station,
    required this.icon,
    required this.routeType,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {

    return Card(
      elevation: 8,
      child: Padding(
        padding:
            const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              icon,
              size: 36,
            ),

            const SizedBox(
              width: 16,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,

                children: [
                  Text(
                    station.stopName,
                    style:
                        const TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 4,
                  ),

                  Text(routeType),

                  const SizedBox(
                    height: 4,
                  ),

                  Text(
                    '${station.latitude},'
                    '${station.longitude}',
                  ),

                  const SizedBox(
                    height: 4,
                  ),

                  Text(
                    station.routeName,
                    style:
                        const TextStyle(
                      color: Colors.blue,
                      fontWeight:
                          FontWeight.w500,
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  SizedBox(
                    width: double.infinity,
                    child:
                        OutlinedButton.icon(
                      onPressed: onBackPressed,
                      icon: const Icon(
                        Icons.arrow_back,
                      ),

                      label: const Text(
                        "Back to Nearby Stations List",
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}