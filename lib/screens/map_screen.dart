import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../providers/station_provider.dart';
import '../models/station_model.dart';
import '../providers/route_provider.dart';
import '../widgets/station_info_card.dart';
import '../widgets/nearby_station_list.dart';
import '../widgets/search_results_widgets.dart';
import '../widgets/route_details_card.dart';
import '../helpers/marker_helper.dart';
import '../helpers/camera_helper.dart';
import '../widgets/map_widget.dart';
import '../widgets/search_bar_widget.dart';
import '../helpers/location_helper.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? mapController;
  Station? selectedStation;
  bool showNearbyMarkers = false;
  bool showNearbyList = false;
  bool isRouteCardExpanded = false;

  static const LatLng _defaultPosition = LatLng(3.1390, 101.6869);

  LatLng currentMapCenter = _defaultPosition;

  //from station
  final TextEditingController fromController = TextEditingController();

  //to station
  final TextEditingController toController = TextEditingController();

  //selected stations
  Station? fromStation;
  Station? toStation;

  bool isSelectingFrom = false;
  bool isSelectingTo = false;

  List<LatLng> getAllRoutePoints() {
    List<LatLng> allPoints = [];

    final routeLegs = context.read<RouteProvider>().routeLegs;

    for (var leg in routeLegs) {
      allPoints.addAll(
        leg.points,
      );
    }
    return allPoints;
  }

  @override
  Widget build(BuildContext context) {
    final stationProvider = context.watch<StationProvider>();
    final routeProvider = context.watch<RouteProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Journey Planner',
        ),
      ),
      body: Stack(
        children: [
          MapWidget(
            initialCameraPosition: const CameraPosition(
              target: _defaultPosition,
              zoom: 15,
            ),
            markers: {
              // NEARBY MARKERS
              if (showNearbyMarkers)
                ...buildMarkers(
                  stationProvider.stations,
                  onMarkerTap: (station) {
                    setState(() {
                      selectedStation = station;

                      showNearbyList = false;
                    });

                    mapController?.animateCamera(
                      CameraUpdate.newLatLngZoom(
                        LatLng(
                          station.latitude,
                          station.longitude,
                        ),
                        16,
                      ),
                    );
                  },
                ),

              // FROM / TO
              ...buildRouteMarkers(
                fromStation: fromStation,
                toStation: toStation,
              ),

              // JOURNEY
              ...buildJourneyMarkers(
                routeProvider.routeStations,
              ),
            },
            polylines: {
              ...routeProvider.routeLegs.map(
                (leg) {
                  return Polyline(
                    polylineId: PolylineId(leg.routeId),
                    points: leg.points,
                    width: leg.isWalking ? 4 : 6,
                    color: leg.color,
                    patterns: leg.isWalking
                        ? [PatternItem.dash(20), PatternItem.gap(10)]
                        : [],
                  );
                },
              ),
            },
            myLocationEnabled: true,
            zoomControlsEnabled: false,
            onCameraMove: (position) {
              currentMapCenter = position.target;
            },
            onTap: (_) {
              context.read<StationProvider>().clearSearchResults();

              setState(() {
                showNearbyMarkers = false;
                showNearbyList = false;
                selectedStation = null;
                isSelectingFrom = false;
                isSelectingTo = false;
                isRouteCardExpanded = false;
              });
            },
            onMapCreated: (controller) async {
              mapController = controller;

              final currentLocation = await getCurrentLocation();

              if (currentLocation != null) {
                currentMapCenter = currentLocation;

                mapController?.animateCamera(
                  CameraUpdate.newLatLngZoom(
                    currentLocation,
                    15,
                  ),
                );
              }
            },
          ),

          SearchBarWidget(
            fromController: fromController,
            toController: toController,
            onFromTap: () {
              setState(() {
                isSelectingFrom = true;

                isSelectingTo = false;
              });
            },
            onToTap: () {
              setState(() {
                isSelectingFrom = false;

                isSelectingTo = true;
              });
            },
            onFromChanged: (value) async {
              if (value.isEmpty) {
                return;
              }

              await context.read<StationProvider>().searchStations(
                    value,
                  );
            },
            onToChanged: (value) async {
              if (value.isEmpty) {
                return;
              }

              await context.read<StationProvider>().searchStations(
                    value,
                  );
            },
            onFindRoute: () async {
              if (fromStation == null || toStation == null) {
                return;
              }

              await context.read<RouteProvider>().generateRoute(
                    fromLat: fromStation!.latitude,
                    fromLng: fromStation!.longitude,
                    toLat: toStation!.latitude,
                    toLng: toStation!.longitude,
                  );

              setState(() {
                showNearbyList = false;
                showNearbyMarkers = false;
                isRouteCardExpanded = true;
              });

              final allPoints = getAllRoutePoints();

              if (allPoints.isNotEmpty) {
                await Future.delayed(
                  const Duration(milliseconds: 300),
                );

                fitCameraToPoints(mapController, allPoints);
              }
            },
            onClearRoute: _clearRoute,
          ),

          if (!showNearbyList)
            Positioned(
              top: 230,
              left: 0,
              right: 0,
              child: Center(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await context.read<StationProvider>().loadNearbyStations(
                        latitude: currentMapCenter.latitude,
                        longitude: currentMapCenter.longitude);

                    final stations = context.read<StationProvider>().stations;

                    final points = stations.map((station) {
                      return LatLng(
                        station.latitude,
                        station.longitude,
                      );
                    }).toList();

                    fitCameraToPoints(mapController, points);

                    setState(() {
                      showNearbyMarkers = true;
                      showNearbyList = true;
                      selectedStation = null;
                    });
                  },
                  icon: const Icon(Icons.location_on),
                  label: const Text("Stations in this Area"),
                ),
              ),
            ),

          if (showNearbyList)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: NearbyStationList(
                stations: stationProvider.stations,
                getIconForType: getIconForType,
                convertRouteType: convertRouteType,
                onStationTap: (station) {
                  setState(() {
                    selectedStation = station;
                    showNearbyList = false;
                  });

                  mapController?.animateCamera(
                    CameraUpdate.newLatLngZoom(
                      LatLng(
                        station.latitude,
                        station.longitude,
                      ),
                      16,
                    ),
                  );

                  mapController?.showMarkerInfoWindow(
                    MarkerId(station.stopId),
                  );
                },
              ),
            ),

          if (stationProvider.searchResults.isNotEmpty)
            Positioned(
              top: isSelectingFrom ? 85 : 155,
              left: 16,
              right: 16,
              child: SearchResultsWidget(
                stations: stationProvider.searchResults,
                getIconForType: getIconForType,
                convertRouteType: convertRouteType,
                onStationTap: (station) {
                  // FROM
                  if (isSelectingFrom) {
                    fromStation = station;

                    fromController.text = station.stopName;
                  }

                  // TO
                  else {
                    toStation = station;
                    toController.text = station.stopName;
                  }
                  context.read<StationProvider>().clearSearchResults();
                  isSelectingFrom = false;
                  isSelectingTo = false;

                  setState(() {
                    showNearbyList = false;
                    showNearbyMarkers = false;
                  });

                  // MOVE CAMERA
                  mapController?.animateCamera(
                    CameraUpdate.newLatLngZoom(
                      LatLng(
                        station.latitude,
                        station.longitude,
                      ),
                      16,
                    ),
                  );
                },
              ),
            ),

          Positioned(
            right: 16,
            bottom: showNearbyList ? 270 : 100,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              onPressed: () async {
                final currentLocation = await getCurrentLocation();

                if (currentLocation != null) {
                  currentMapCenter = currentLocation;

                  mapController?.animateCamera(
                    CameraUpdate.newLatLngZoom(
                      currentLocation,
                      15,
                    ),
                  );
                }
              },
              child: const Icon(
                Icons.my_location,
                color: Colors.black,
              ),
            ),
          ),

          Positioned(
            right: 16,
            bottom: isRouteCardExpanded ? 380 : 160,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoomIn',
                  backgroundColor: Colors.white,
                  onPressed: () async {
                    final zoom = await mapController?.getZoomLevel() ?? 15;

                    mapController?.animateCamera(
                      CameraUpdate.zoomTo(zoom + 1),
                    );
                  },
                  child: const Icon(
                    Icons.add,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'zoomOut',
                  backgroundColor: Colors.white,
                  onPressed: () async {
                    final zoom = await mapController?.getZoomLevel() ?? 15;

                    mapController?.animateCamera(
                      CameraUpdate.zoomTo(zoom - 1),
                    );
                  },
                  child: const Icon(
                    Icons.remove,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),

          /// STATION INFO CARD
          if (selectedStation != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: StationInfoCard(
                station: selectedStation!,
                icon: getIconForType(
                  convertRouteType(
                    selectedStation!.routeType,
                  ),
                ),
                routeType: convertRouteType(
                  selectedStation!.routeType,
                ).toString().split('.').last.toUpperCase(),
                onBackPressed: () {
                  setState(() {
                    selectedStation = null;

                    showNearbyList = true;
                  });
                },
              ),
            ),

          if (stationProvider.isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),

          if (routeProvider.isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),

              child: const Center(child: CircularProgressIndicator()
              ),
            ),

          if (routeProvider.routeLegs.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: RouteDetailsCard(
                routeLegs: routeProvider.routeLegs,
                journeyOptions: routeProvider.journeyOptions,
                selectedRouteIndex: routeProvider.selectedRouteIndex,
                onRouteSelected: (index) {
                  routeProvider.selectRoute(index);

                  final allPoints = getAllRoutePoints();

                  fitCameraToPoints(mapController, allPoints);
                },
                isExpanded: isRouteCardExpanded,
                onToggle: () {
                  setState(() {
                    isRouteCardExpanded = !isRouteCardExpanded;
                  });
                },
              ),
            ),
        ],
      ),
    );
  }

  void _clearRoute() {
    context.read<RouteProvider>().clearRoute();

    fromController.clear();
    toController.clear();

    fromStation = null;
    toStation = null;

    selectedStation = null;
    showNearbyMarkers = false;
    showNearbyList = false;

    context.read<StationProvider>().clearSearchResults();
    setState(() {});
  }
}
