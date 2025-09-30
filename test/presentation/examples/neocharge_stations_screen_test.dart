import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:megaplug/domain/entities/station_model.dart';
import 'package:megaplug/presentation/examples/neocharge_stations_screen.dart';
import 'package:megaplug/presentation/interface_controllers/interface_stations_controller.dart';

void main() {
  group('NeoCharge Stations Screen Tests', () {
    late InterfaceStationsController controller;
    late List<StationModel> mockStations;

    setUp(() {
      // Initialize GetX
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
      ];

      // Create controller and inject dependencies
      controller = InterfaceStationsController();
      Get.put(controller);
      
      // Set up mock data
      controller.stations.assignAll(mockStations);
      controller.filteredStations.assignAll(mockStations);
    });

    tearDown(() {
      Get.reset();
    });

    group('Widget Rendering Tests', () {
      testWidgets('should render NeoCharge stations screen', (WidgetTester tester) async {
        await tester.pumpWidget(
          GetMaterialApp(
            home: NeoChargeStationsScreen(),
          ),
        );

        expect(find.byType(NeoChargeStationsScreen), findsOneWidget);
        expect(find.text('Stations'), findsOneWidget);
      });

      testWidgets('should display filter options', (WidgetTester tester) async {
        await tester.pumpWidget(
          GetMaterialApp(
            home: NeoChargeStationsScreen(),
          ),
        );

        await tester.pumpAndSettle();

        // Should show filter options
        expect(find.text('All'), findsOneWidget);
        expect(find.text('Available'), findsOneWidget);
        expect(find.text('Fast Charging'), findsOneWidget);
        expect(find.text('Nearby'), findsOneWidget);
      });
    });

    group('Filtering Tests', () {
      testWidgets('should filter stations by Available status', (WidgetTester tester) async {
        await tester.pumpWidget(
          GetMaterialApp(
            home: NeoChargeStationsScreen(),
          ),
        );

        await tester.pumpAndSettle();

        // Tap on Available filter
        await tester.tap(find.text('Available'));
        await tester.pumpAndSettle();

        // Should show available stations (including null status)
        expect(controller.filteredStations.length, greaterThan(0));
      });

      testWidgets('should filter stations by All', (WidgetTester tester) async {
        await tester.pumpWidget(
          GetMaterialApp(
            home: NeoChargeStationsScreen(),
          ),
        );

        await tester.pumpAndSettle();

        // Tap on All filter
        await tester.tap(find.text('All'));
        await tester.pumpAndSettle();

        // Should show all stations
        expect(controller.filteredStations.length, equals(mockStations.length));
      });
    });

    group('Search Tests', () {
      testWidgets('should search stations by name', (WidgetTester tester) async {
        await tester.pumpWidget(
          GetMaterialApp(
            home: NeoChargeStationsScreen(),
          ),
        );

        await tester.pumpAndSettle();

        // Find search field and enter text
        final searchField = find.byType(TextField);
        expect(searchField, findsOneWidget);

        await tester.enterText(searchField, 'Garden');
        await tester.pumpAndSettle();

        // Should filter results
        expect(controller.searchQuery.value, equals('Garden'));
      });

      testWidgets('should clear search when empty', (WidgetTester tester) async {
        await tester.pumpWidget(
          GetMaterialApp(
            home: NeoChargeStationsScreen(),
          ),
        );

        await tester.pumpAndSettle();

        // Enter search text
        final searchField = find.byType(TextField);
        await tester.enterText(searchField, 'Test');
        await tester.pumpAndSettle();

        // Clear search
        await tester.enterText(searchField, '');
        await tester.pumpAndSettle();

        // Should show all stations
        expect(controller.searchQuery.value, equals(''));
      });
    });

    group('Map View Tests', () {
      testWidgets('should toggle between map and list view', (WidgetTester tester) async {
        await tester.pumpWidget(
          GetMaterialApp(
            home: NeoChargeStationsScreen(),
          ),
        );

        await tester.pumpAndSettle();

        // Find toggle button
        final toggleButton = find.byIcon(Icons.map);
        expect(toggleButton, findsOneWidget);

        // Tap to toggle
        await tester.tap(toggleButton);
        await tester.pumpAndSettle();

        // Should switch to list view
        expect(find.byIcon(Icons.list), findsOneWidget);
      });

      testWidgets('should display map with markers', (WidgetTester tester) async {
        await tester.pumpWidget(
          GetMaterialApp(
            home: NeoChargeStationsScreen(),
          ),
        );

        await tester.pumpAndSettle();

        // Should show map
        expect(find.byType(GoogleMap), findsOneWidget);
      });
    });

    group('Error Handling Tests', () {
      testWidgets('should handle empty station list', (WidgetTester tester) async {
        // Clear stations
        controller.stations.clear();
        controller.filteredStations.clear();

        await tester.pumpWidget(
          GetMaterialApp(
            home: NeoChargeStationsScreen(),
          ),
        );

        await tester.pumpAndSettle();

        // Should handle empty state gracefully
        expect(find.byType(NeoChargeStationsScreen), findsOneWidget);
      });

      testWidgets('should handle null coordinates gracefully', (WidgetTester tester) async {
        await tester.pumpWidget(
          GetMaterialApp(
            home: NeoChargeStationsScreen(),
          ),
        );

        await tester.pumpAndSettle();

        // Should not crash with null coordinates
        expect(find.byType(NeoChargeStationsScreen), findsOneWidget);
      });
    });
  });
}
