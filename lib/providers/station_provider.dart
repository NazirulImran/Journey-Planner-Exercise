import 'package:flutter/material.dart';
import '../models/station_model.dart';
import '../services/api_service.dart';

class StationProvider extends ChangeNotifier{

  final ApiService _apiService = ApiService();

  List<Station> stations = [];

  bool isLoading = false;

  String? errorMessage;

  //Load Nearby Stations
  Future<void> loadNearbyStations({
    required double latitude,
    required double longitude,
  }) async {

    try {

      isLoading = true;
      notifyListeners();

      stations = await _apiService.fetchNearbyStations(
        latitude: latitude, 
        longitude: longitude
      );

      errorMessage = null;

    } catch (e) {
      errorMessage = e.toString();
    }

    finally {
      isLoading = false;
      notifyListeners();
    }

  }

  //Search Stations
  List<Station> searchResults = [];

  Future<void> searchStations (
    String query,
  ) async {
    try{
      searchResults = await _apiService.searchStations(query);
      notifyListeners();
    } 
    
    catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  void clearSearchResults() {
    searchResults = [];
    notifyListeners();
  }

}