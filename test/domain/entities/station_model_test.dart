import 'package:flutter_test/flutter_test.dart';
import 'package:megaplug/domain/entities/station_model.dart';
import 'package:megaplug/config/extension/station_status.dart';

void main() {
  group('StationModel Tests', () {
    group('Coordinate Parsing Tests', () {
      test('should parse double coordinates correctly', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': 30.0444,
          'longitude': 31.2357,
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.latitude, equals(30.0444));
        expect(station.longitude, equals(31.2357));
        expect(station.latitude, isA<double>());
        expect(station.longitude, isA<double>());
      });

      test('should parse string coordinates correctly', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': '30.0444',
          'longitude': '31.2357',
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.latitude, equals(30.0444));
        expect(station.longitude, equals(31.2357));
        expect(station.latitude, isA<double>());
        expect(station.longitude, isA<double>());
      });

      test('should parse integer coordinates correctly', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': 30,
          'longitude': 31,
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.latitude, equals(30.0));
        expect(station.longitude, equals(31.0));
        expect(station.latitude, isA<double>());
        expect(station.longitude, isA<double>());
      });

      test('should handle null coordinates', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': null,
          'longitude': null,
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.latitude, isNull);
        expect(station.longitude, isNull);
      });

      test('should handle invalid coordinate strings', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': 'invalid',
          'longitude': 'not_a_number',
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.latitude, isNull);
        expect(station.longitude, isNull);
      });

      test('should handle missing coordinate fields', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'status': 'Available',
          'charging_points': [],
          // latitude and longitude are missing
        };

        final station = StationModel.fromJson(json);
        
        expect(station.latitude, isNull);
        expect(station.longitude, isNull);
      });
    });

    group('Status Parsing Tests', () {
      test('should parse available status', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': 30.0444,
          'longitude': 31.2357,
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.status, equals('Available'));
      });

      test('should parse null status', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': 30.0444,
          'longitude': 31.2357,
          'status': null,
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.status, isNull);
      });

      test('should parse different status values', () {
        final statuses = ['Available', 'In Use', 'Unavailable', 'Maintenance'];
        
        for (final status in statuses) {
          final json = {
            'id': '1',
            'name_en': 'Test Station',
            'name_ar': 'محطة تجريبية',
            'address_en': 'Test Address',
            'address_ar': 'عنوان تجريبي',
            'latitude': 30.0444,
            'longitude': 31.2357,
            'status': status,
            'charging_points': [],
          };

          final station = StationModel.fromJson(json);
          expect(station.status, equals(status));
        }
      });
    });

    group('Name and Address Tests', () {
      test('should handle null names gracefully', () {
        final json = {
          'id': '1',
          'name_en': null,
          'name_ar': null,
          'address_en': null,
          'address_ar': null,
          'latitude': 30.0444,
          'longitude': 31.2357,
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.getName(), equals('Unknown Station'));
        expect(station.getAddress(), equals('Address not available'));
      });

      test('should return English names by default', () {
        final json = {
          'id': '1',
          'name_en': 'English Name',
          'name_ar': 'الاسم العربي',
          'address_en': 'English Address',
          'address_ar': 'العنوان العربي',
          'latitude': 30.0444,
          'longitude': 31.2357,
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.getName(), equals('English Name'));
        expect(station.getAddress(), equals('English Address'));
      });

      test('should handle empty strings', () {
        final json = {
          'id': '1',
          'name_en': '',
          'name_ar': '',
          'address_en': '',
          'address_ar': '',
          'latitude': 30.0444,
          'longitude': 31.2357,
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.getName(), equals('Unknown Station'));
        expect(station.getAddress(), equals('Address not available'));
      });
    });

    group('Charging Points Tests', () {
      test('should handle empty charging points', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': 30.0444,
          'longitude': 31.2357,
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.chargingPoints, isEmpty);
        expect(station.getTotalConnectors(), equals(0));
        expect(station.hasDcConnectors(), isFalse);
      });

      test('should handle null charging points', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': 30.0444,
          'longitude': 31.2357,
          'status': 'Available',
          'charging_points': null,
        };

        final station = StationModel.fromJson(json);
        
        expect(station.chargingPoints, isNull);
        expect(station.getTotalConnectors(), equals(0));
        expect(station.hasDcConnectors(), isFalse);
      });

      test('should calculate total connectors correctly', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': 30.0444,
          'longitude': 31.2357,
          'status': 'Available',
          'charging_points': [
            {
              'connectors': [
                {'id': '1', 'is_dc': false},
                {'id': '2', 'is_dc': true},
              ]
            },
            {
              'connectors': [
                {'id': '3', 'is_dc': false},
              ]
            }
          ],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.getTotalConnectors(), equals(3));
        expect(station.hasDcConnectors(), isTrue);
      });
    });

    group('Station Status Extension Tests', () {
      test('should map status to correct enum', () {
        final testCases = [
          {'status': 'Available', 'expected': StationStatus.available},
          {'status': 'In Use', 'expected': StationStatus.inUse},
          {'status': 'Unavailable', 'expected': StationStatus.unavailable},
          {'status': 'Maintenance', 'expected': StationStatus.area},
          {'status': null, 'expected': StationStatus.area},
          {'status': 'Unknown', 'expected': StationStatus.area},
        ];

        for (final testCase in testCases) {
          final json = {
            'id': '1',
            'name_en': 'Test Station',
            'name_ar': 'محطة تجريبية',
            'address_en': 'Test Address',
            'address_ar': 'عنوان تجريبي',
            'latitude': 30.0444,
            'longitude': 31.2357,
            'status': testCase['status'],
            'charging_points': [],
          };

          final station = StationModel.fromJson(json);
          expect(station.getStationStatus(), equals(testCase['expected']));
        }
      });
    });

    group('Location Tests', () {
      test('should return correct location for valid coordinates', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': 30.0444,
          'longitude': 31.2357,
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.location.latitude, equals(30.0444));
        expect(station.location.longitude, equals(31.2357));
      });

      test('should return default location for null coordinates', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': null,
          'longitude': null,
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.location.latitude, equals(0.0));
        expect(station.location.longitude, equals(0.0));
      });
    });

    group('Edge Cases Tests', () {
      test('should handle completely empty JSON', () {
        final json = <String, dynamic>{};
        
        final station = StationModel.fromJson(json);
        
        expect(station.id, isNull);
        expect(station.nameEn, isNull);
        expect(station.nameAr, isNull);
        expect(station.addressEn, isNull);
        expect(station.addressAr, isNull);
        expect(station.latitude, isNull);
        expect(station.longitude, isNull);
        expect(station.status, isNull);
        expect(station.chargingPoints, isEmpty);
      });

      test('should handle malformed JSON gracefully', () {
        final json = {
          'id': 123, // Wrong type
          'name_en': 456, // Wrong type
          'latitude': 'not_a_number',
          'longitude': 'also_not_a_number',
          'status': 789, // Wrong type
        };
        
        final station = StationModel.fromJson(json);
        
        // Should not crash and should handle gracefully
        expect(station.id, equals('123'));
        expect(station.nameEn, equals(456));
        expect(station.latitude, isNull);
        expect(station.longitude, isNull);
        expect(station.status, equals('789'));
      });

      test('should handle very large coordinate values', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': 999999.999999,
          'longitude': -999999.999999,
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.latitude, equals(999999.999999));
        expect(station.longitude, equals(-999999.999999));
      });

      test('should handle very small coordinate values', () {
        final json = {
          'id': '1',
          'name_en': 'Test Station',
          'name_ar': 'محطة تجريبية',
          'address_en': 'Test Address',
          'address_ar': 'عنوان تجريبي',
          'latitude': 0.000001,
          'longitude': -0.000001,
          'status': 'Available',
          'charging_points': [],
        };

        final station = StationModel.fromJson(json);
        
        expect(station.latitude, equals(0.000001));
        expect(station.longitude, equals(-0.000001));
      });
    });
  });
}
