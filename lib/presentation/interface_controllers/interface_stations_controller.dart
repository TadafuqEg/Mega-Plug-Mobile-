import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/domain/interfaces/presentation_interfaces.dart';
import 'package:megaplug/domain/container/domain_container.dart';
import 'package:megaplug/domain/entities/station_model.dart';

/// Interface-based Stations Controller
/// This controller uses domain interfaces instead of direct repository access
/// Allows creating multiple presentation layers with same functionality
class InterfaceStationsController extends GetxController with WidgetsBindingObserver {
  static InterfaceStationsController get to => Get.find<InterfaceStationsController>();
  
  // Use domain interfaces instead of concrete repositories
  late final IStationUseCase _stationUseCase;
  late final INotificationUseCase _notificationUseCase;
  late final ILocationUseCase _locationUseCase;

  InterfaceStationsController() {
    // Get use cases from domain container
    final domain = DomainContainer.instance;
    _stationUseCase = domain.stationUseCase;
    _notificationUseCase = domain.notificationUseCase;
    _locationUseCase = domain.locationUseCase;
  }

  // Reactive state
  final RxList<StationModel> stations = <StationModel>[].obs;
  final RxList<StationModel> filteredStations = <StationModel>[].obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedFilter = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSearching = false.obs;
  final RxInt unreadNotificationsCount = 0.obs;
  final RxList<String> filterOptions = <String>['All', 'Available', 'Fast Charging', 'Nearby'].obs;

  // Map related
  final RxBool mapView = true.obs;
  final RxDouble cameraZoom = 15.0.obs;
  final Rx<Map<String, double>?> currentLocation = Rx<Map<String, double>?>(null);
  
  // No longer using stream subscription - using REST API directly

  /// Public method to load stations
  Future<void> loadStations() async {
    await _loadStations();
  }

  /// Public method to get current location
  Future<void> getMyLocation() async {
    await _getCurrentLocation();
  }

  /// Initialize the controller
  Future<void> initialize() async {
    await loadStations();
    await getMyLocation();
    await _loadNotifications();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Load stations using REST API directly
  Future<void> _loadStations() async {
    isLoading.value = true;
    
    try {
      print('🌐 Loading stations from REST API...');
      
      // Use domain interface to get stations from REST API
      final stationsList = await _stationUseCase.getStations();
      
      print('📍 Received ${stationsList.length} stations from REST API');
      for (var station in stationsList.take(3)) {
        print('  - ${station.id}: ${station.nameEn} at (${station.latitude}, ${station.longitude})');
      }
      
      stations.assignAll(stationsList);
      print('📊 Total stations loaded: ${stations.length}');
      print('🔍 Applying initial filters...');
      _applyFilters();
      isLoading.value = false;
    } catch (e) {
      print('Error loading stations from REST API: $e');
      isLoading.value = false;
    }
  }

  /// Load notifications using domain interface
  Future<void> _loadNotifications() async {
    try {
      unreadNotificationsCount.value = await _notificationUseCase.getUnreadNotificationCount();
    } catch (e) {
      print('Error loading notifications: $e');
    }
  }

  /// Get current location using domain interface
  Future<void> _getCurrentLocation() async {
    try {
      currentLocation.value = await _locationUseCase.getCurrentLocation();
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  /// Search stations using domain interface
  Future<void> searchStations(String query) async {
    searchQuery.value = query;
    isSearching.value = true;
    
    try {
      if (query.isEmpty) {
        filteredStations.assignAll(stations);
      } else {
        // Use domain interface to search stations
        final searchResults = await _stationUseCase.searchStations(query);
        filteredStations.assignAll(searchResults);
      }
    } catch (e) {
      print('Error searching stations: $e');
    } finally {
      isSearching.value = false;
    }
  }

  /// Filter stations
  void filterStations(String filter) {
    selectedFilter.value = filter;
    _applyFilters();
  }

  /// Apply filters to stations
  void _applyFilters() {
    print('🔍 Applying filters: selectedFilter=${selectedFilter.value}, searchQuery="${searchQuery.value}"');
    print('📊 Total stations before filtering: ${stations.length}');
    
    List<StationModel> filtered = stations.where((station) {
      // Apply search filter
      if (searchQuery.value.isNotEmpty) {
        bool matchesSearch = station.getName().toLowerCase().contains(searchQuery.value.toLowerCase()) ||
            station.getAddress().toLowerCase().contains(searchQuery.value.toLowerCase());
        if (!matchesSearch) {
          print('❌ Station ${station.id} filtered out by search: "${station.getName()}"');
          return false;
        }
      }

      // Apply category filter
      switch (selectedFilter.value) {
        case 'Available':
          bool isAvailable = station.status == 'Available' || station.status == null;
          if (!isAvailable) print('❌ Station ${station.id} filtered out by Available filter: status=${station.status}');
          return isAvailable;
        case 'Fast Charging':
          bool hasDc = station.hasDcConnectors();
          if (!hasDc) print('❌ Station ${station.id} filtered out by Fast Charging filter: hasDc=$hasDc');
          return hasDc;
        case 'Nearby':
          bool isNearby = _isNearbyStation(station);
          if (!isNearby) print('❌ Station ${station.id} filtered out by Nearby filter');
          return isNearby;
        default:
          print('✅ Station ${station.id} passed All filter: ${station.getName()}');
          return true;
      }
    }).toList();

    print('📊 Filtered stations count: ${filtered.length}');
    for (var station in filtered.take(5)) {
      print('  - ${station.id}: ${station.getName()} (${station.status})');
    }
    
    filteredStations.assignAll(filtered);
  }

  /// Check if station is nearby
  bool _isNearbyStation(StationModel station) {
    if (currentLocation.value == null || station.latitude == null || station.longitude == null) {
      return false;
    }
    
    final distance = _locationUseCase.calculateDistance(
      currentLocation.value!['latitude']!,
      currentLocation.value!['longitude']!,
      station.latitude!,
      station.longitude!,
    );
    
    return distance <= 10.0; // Within 10km
  }

  /// Refresh stations data
  Future<void> refreshStations() async {
    await _loadStations();
    await _loadNotifications();
  }

  /// Toggle map view
  void toggleMapView() {
    mapView.value = !mapView.value;
  }

  /// Get station details using domain interface
  Future<void> getStationDetails(String stationId) async {
    try {
      final details = await _stationUseCase.getStationDetails(stationId);
      if (details != null) {
        // Handle station details
        Get.snackbar('Station Details', 'Details loaded for station $stationId');
      }
    } catch (e) {
      print('Error getting station details: $e');
    }
  }

  /// Get formatted station count
  String get formattedStationCount => '${filteredStations.length} stations found';

  /// Get formatted notification count
  String get formattedNotificationCount => unreadNotificationsCount.value > 99 
      ? '99+' 
      : unreadNotificationsCount.value.toString();

  /// Check if search is active
  bool get isSearchActive => searchQuery.value.isNotEmpty;
}
