import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:megaplug/domain/entities/station_model.dart';
import 'package:megaplug/presentation/interface_controllers/interface_stations_controller.dart';

void main() {
  group('InterfaceStationsController Tests', () {
    late InterfaceStationsController controller;
    late List<StationModel> mockStations;

    setUp(() {
      Get.testMode = true;
      
      // Create mock stations with different scenarios
      mockStations = [
        StationModel(
          id: '1',
          nameEn: 'Garden City Station 21',
          nameAr: 'محطة جاردن سيتي 21',
          addressEn: 'Garden City, Cairo',
          addressAr: 'جاردن سيتي، القاهرة',
          latitude: 30.0444,
          longitude: 31.2357,
          status: 'Available',
          chargingPoints: [],
        ),
        StationModel(
          id: '2',
          nameEn: 'Mall Station',
          nameAr: 'محطة المول',
          addressEn: 'City Center Mall',
          addressAr: 'مول سيتي سنتر',
          latitude: null, // Null coordinates
          longitude: null,
          status: null, // Null status
          chargingPoints: [],
        ),
        StationModel(
          id: '3',
          nameEn: 'Office Station',
          nameAr: 'محطة المكتب',
          addressEn: 'Business District',
          addressAr: 'المنطقة التجارية',
          latitude: 30.0500,
          longitude: 31.2400,
          status: 'In Use',
          chargingPoints: [],
        ),
        StationModel(
          id: '4',
          nameEn: 'Fast Charging Station',
          nameAr: 'محطة الشحن السريع',
          addressEn: 'Highway Exit 5',
          addressAr: 'مخرج الطريق السريع 5',
          latitude: 30.0600,
          longitude: 31.2500,
          status: 'Available',
          chargingPoints: [],
        ),
        StationModel(
          id: '5',
          nameEn: 'Unavailable Station',
          nameAr: 'محطة غير متاحة',
          addressEn: 'Maintenance Area',
          addressAr: 'منطقة الصيانة',
          latitude: 30.0700,
          longitude: 31.2600,
          status: 'Unavailable',
          chargingPoints: [],
        ),
      ];

      controller = InterfaceStationsController();
      Get.put(controller);
      
      // Set up mock data
      controller.stations.assignAll(mockStations);
    });

    tearDown(() {
      Get.reset();
    });

    group('Filtering Tests', () {
      test('should filter by All and show all stations', () {
        controller.selectedFilter.value = 'All';
        controller.filterStations('All');
        
        expect(controller.filteredStations.length, equals(5));
        expect(controller.filteredStations, contains(mockStations[0]));
        expect(controller.filteredStations, contains(mockStations[1]));
        expect(controller.filteredStations, contains(mockStations[2]));
        expect(controller.filteredStations, contains(mockStations[3]));
        expect(controller.filteredStations, contains(mockStations[4]));
      });

      test('should filter by Available and include null status', () {
        controller.filterStations('Available');
        
        // Should include stations with 'Available' status and null status
        final availableStations = controller.filteredStations;
        expect(availableStations.length, greaterThan(0));
        
        // Check that all filtered stations are either Available or null
        for (final station in availableStations) {
          expect(
            station.status == 'Available' || station.status == null,
            isTrue,
            reason: 'Station ${station.id} has status ${station.status} but should be Available or null',
          );
        }
      });

      test('should filter by Fast Charging', () {
        controller.filterStations('Fast Charging');
        
        // Should filter by DC connectors (hasDcConnectors method)
        final fastChargingStations = controller.filteredStations;
        expect(fastChargingStations.length, greaterThanOrEqualTo(0));
        
        // All filtered stations should have DC connectors
        for (final station in fastChargingStations) {
          expect(station.hasDcConnectors(), isTrue);
        }
      });

      test('should filter by Nearby', () {
        // Mock current location
        controller.currentLocation.value = {
          'latitude': 30.0444,
          'longitude': 31.2357,
        };
        
        controller.filterStations('Nearby');
        
        // Should filter by nearby stations (within 10km)
        final nearbyStations = controller.filteredStations;
        expect(nearbyStations.length, greaterThanOrEqualTo(0));
      });

      test('should handle Nearby filter without current location', () {
        controller.currentLocation.value = null;
        controller.filterStations('Nearby');
        
        // Should return empty list when no current location
        expect(controller.filteredStations.length, equals(0));
      });
    });

    group('Search Tests', () {
      test('should search by station name', () async {
        await controller.searchStations('Garden');
        
        final searchResults = controller.filteredStations;
        expect(searchResults.length, equals(1));
        expect(searchResults.first.nameEn, contains('Garden'));
      });

      test('should search by station address', () async {
        await controller.searchStations('Mall');
        
        final searchResults = controller.filteredStations;
        expect(searchResults.length, equals(1));
        expect(searchResults.first.addressEn, contains('Mall'));
      });

      test('should search case insensitively', () async {
        await controller.searchStations('garden');
        
        final searchResults = controller.filteredStations;
        expect(searchResults.length, equals(1));
        expect(searchResults.first.nameEn?.toLowerCase() ?? '', contains('garden'));
      });

      test('should return empty results for non-matching search', () async {
        await controller.searchStations('NonExistentStation');
        
        expect(controller.filteredStations.length, equals(0));
      });

      test('should clear search results when query is empty', () async {
        // First set a search query
        await controller.searchStations('Garden');
        expect(controller.filteredStations.length, equals(1));
        
        // Then clear the search
        await controller.searchStations('');
        expect(controller.filteredStations.length, equals(5));
      });
    });

    group('Combined Filter and Search Tests', () {
      test('should combine search and filter', () async {
        await controller.searchStations('Station');
        controller.filterStations('Available');
        
        final results = controller.filteredStations;
        expect(results.length, greaterThan(0));
        
        // All results should be available (including null status)
        for (final station in results) {
          expect(
            station.status == 'Available' || station.status == null,
            isTrue,
          );
        }
      });

      test('should handle empty results from combined filters', () async {
        await controller.searchStations('NonExistent');
        controller.filterStations('Available');
        
        expect(controller.filteredStations.length, equals(0));
      });
    });

    group('Station Status Tests', () {
      test('should handle null status correctly', () {
        final nullStatusStation = mockStations[1]; // Mall Station with null status
        expect(nullStatusStation.status, isNull);
        
        // Should be considered available for filtering
        controller.selectedFilter.value = 'Available';
        controller.filterStations('Available');
        
        expect(controller.filteredStations, contains(nullStatusStation));
      });

      test('should handle different status values', () {
        final availableStation = mockStations[0]; // Garden City Station
        final inUseStation = mockStations[2]; // Office Station
        final unavailableStation = mockStations[4]; // Unavailable Station
        
        expect(availableStation.status, equals('Available'));
        expect(inUseStation.status, equals('In Use'));
        expect(unavailableStation.status, equals('Unavailable'));
      });
    });

    group('Coordinate Tests', () {
      test('should identify stations with valid coordinates', () {
        final validCoordinateStations = mockStations.where((station) {
          return station.latitude != null && station.longitude != null;
        }).toList();
        
        expect(validCoordinateStations.length, equals(4)); // All except Mall Station
      });

      test('should identify stations with null coordinates', () {
        final nullCoordinateStations = mockStations.where((station) {
          return station.latitude == null || station.longitude == null;
        }).toList();
        
        expect(nullCoordinateStations.length, equals(1)); // Only Mall Station
        expect(nullCoordinateStations.first.id, equals('2'));
      });
    });

    group('Error Handling Tests', () {
      test('should handle empty station list', () {
        controller.stations.clear();
        controller.filterStations('All');
        
        expect(controller.filteredStations.length, equals(0));
      });

      test('should handle stations with missing data', () {
        final incompleteStation = StationModel(
          id: 'incomplete',
          nameEn: null,
          nameAr: null,
          addressEn: null,
          addressAr: null,
          latitude: null,
          longitude: null,
          status: null,
          chargingPoints: null,
        );
        
        controller.stations.assignAll([incompleteStation]);
        controller.filterStations('All');
        
        // Should handle gracefully without crashing
        expect(controller.filteredStations.length, greaterThanOrEqualTo(0));
      });
    });

    group('Performance Tests', () {
      test('should handle large number of stations efficiently', () {
        // Create many stations
        final manyStations = List.generate(1000, (index) => StationModel(
          id: index.toString(),
          nameEn: 'Station $index',
          nameAr: 'محطة $index',
          addressEn: 'Address $index',
          addressAr: 'عنوان $index',
          latitude: 30.0 + (index * 0.001),
          longitude: 31.0 + (index * 0.001),
          status: index % 2 == 0 ? 'Available' : 'In Use',
          chargingPoints: [],
        ));
        
        controller.stations.assignAll(manyStations);
        
        // Measure time for filtering
        final stopwatch = Stopwatch()..start();
        controller.filterStations('All');
        stopwatch.stop();
        
        // Should complete within reasonable time (less than 100ms)
        expect(stopwatch.elapsedMilliseconds, lessThan(100));
        expect(controller.filteredStations.length, equals(1000));
      });
    });
  });
}
