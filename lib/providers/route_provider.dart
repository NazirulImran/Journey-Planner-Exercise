import 'package:flutter/material.dart';
import 'package:week3_map_app/models/route_leg_model.dart';
import '../services/api_service.dart';
import '../models/station_model.dart';
import '../models/journey_option_model.dart';

class RouteProvider extends ChangeNotifier{

  //Polyline points, show options of stations
  List<JourneyOption> journeyOptions = [];

  int selectedRouteIndex = 0;

  JourneyOption? get selectedRoute {
    if(journeyOptions.isEmpty){
      return null;
    }
    return journeyOptions[selectedRouteIndex];
  }

  List<RouteLeg> get routeLegs {
    return selectedRoute?.legs ?? [];
  }

  List<Station> get routeStations {
    return selectedRoute?.stations ?? [];
  }

  bool isLoading = false;

  String? errorMessage;

  void clearRoute(){

    journeyOptions= [];
    selectedRouteIndex = 0;
    errorMessage = null;
    notifyListeners();
  }

  void selectRoute(int index){

    selectedRouteIndex = index;
    notifyListeners();
  }

  final ApiService _apiService = ApiService();

  //generate route/polyline
  Future<void> generateRoute ({

    required double fromLat,
    required double toLat,
    required double fromLng,
    required double toLng,

  }) async {
    try{
      isLoading = true;
      notifyListeners();

      journeyOptions = await _apiService.fetchJourneyOptions(
        fromLat: fromLat,
        fromLng: fromLng,
        toLat: toLat,
        toLng: toLng,
        departureDateTime: DateTime.now().toIso8601String().split('.').first
      );

      selectedRouteIndex = 0;

      print('TOTAL ROUTE OPTIONS: ${journeyOptions.length}');

        errorMessage = null;
        } catch (e) {
          errorMessage = e.toString();
          print('GENERATE ROUTE ERROR: $e');
        }
    finally {
      isLoading = false;
      notifyListeners();
    }
  }

}