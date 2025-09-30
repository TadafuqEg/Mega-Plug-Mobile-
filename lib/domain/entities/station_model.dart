import 'package:google_maps_cluster_manager_2/google_maps_cluster_manager_2.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:megaplug/config/clients/storage/storage_client.dart';
import 'package:megaplug/domain/entities/firebase/firebase_charging_point_model.dart';

import '../../../config/extension/station_status.dart';

class StationModel with ClusterItem {
  StationModel({
    this.id,
    this.nameEn,
    this.nameAr,
    this.latitude,
    this.longitude,
    this.addressAr,
    this.addressEn,
    this.status,
    this.chargingPoints = const [],
    this.image,
  });

  String? id;
  String? nameEn;
  String? addressAr;
  String? addressEn;
  String? nameAr;
  double? latitude;
  double? longitude;
  String? status;
  String? image;

  List<FirebaseChargingPointModel>? chargingPoints;

  StationModel copyWith({
    String? id,
    String? nameEn,
    String? nameAr,
    String? location,
    double? latitude,
    double? longitude,
    String? addressAr,
    String? addressEn,
    String? status,
    List<FirebaseChargingPointModel>? chargingPoints = const [],
    String? image,
  }) =>
      StationModel(
        id: id ?? this.id,
        nameEn: nameEn ?? this.nameEn,
        nameAr: nameAr ?? this.nameAr,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        addressAr: addressAr ?? this.addressAr,
        addressEn: addressEn ?? this.addressEn,
        status: status ?? this.status,
        chargingPoints: chargingPoints ?? this.chargingPoints,
        image: image ?? this.image,
      );

  /// Helper method to safely parse double values from API response
  static double? _parseDouble(dynamic value) {
    print('🔍 _parseDouble called with: $value (type: ${value.runtimeType})');
    
    if (value == null) {
      print('   → Returning null (value is null)');
      return null;
    }
    if (value is double) {
      print('   → Returning double: $value');
      return value;
    }
    if (value is int) {
      print('   → Converting int to double: ${value.toDouble()}');
      return value.toDouble();
    }
    if (value is String) {
      try {
        final result = double.parse(value);
        print('   → Parsed string to double: $result');
        return result;
      } catch (e) {
        print('   → Failed to parse string "$value": $e');
        return null;
      }
    }
    print('   → Returning null (unsupported type: ${value.runtimeType})');
    return null;
  }

  factory StationModel.fromJson(dynamic json) {
    List<FirebaseChargingPointModel> chargingPoints = [];
    
    try {
      print('🔍 Station ${json['id']} charging points parsing:');
      print('   Raw charging_points: ${json['charging_points']} (type: ${json['charging_points'].runtimeType})');
      
      // Handle both Firebase format (Map) and MySQL API format (List)
      if (json['charging_points'] is List) {
        // MySQL API format - charging_points is a List
        final chargingPointsList = json['charging_points'] as List<dynamic>;
        print('   Processing ${chargingPointsList.length} charging points from List');
        chargingPoints = chargingPointsList.map((cp) {
          try {
            print('   Processing charging point: $cp');
            if (cp is Map<String, dynamic>) {
              return FirebaseChargingPointModel.fromJson(cp);
            } else {
              print('   ⚠️ Charging point is not a Map, skipping');
              return null;
            }
          } catch (e) {
            print('   ❌ Error parsing charging point: $e');
            return null;
          }
        }).where((cp) => cp != null).cast<FirebaseChargingPointModel>().toList();
      } else if (json['charging_points'] is Map) {
        // Firebase format - charging_points is a Map
        final chargingPointsMap = json['charging_points'] as Map<String, dynamic>;
        print('   Processing ${chargingPointsMap.length} charging points from Map');
        chargingPoints = chargingPointsMap.entries.map((e) {
          final data = Map<String, dynamic>.from(e.value);
          return FirebaseChargingPointModel.fromJson(data);
        }).toList();
      } else {
        print('   No charging points found or unsupported format');
        chargingPoints = [];
      }
      print('   Successfully parsed ${chargingPoints.length} charging points');
    } catch (e) {
      // Handle parsing errors gracefully
      print('   Error parsing charging points: $e');
      chargingPoints = [];
    }

    final stationId = json['id']?.toString();
    final lat = _parseDouble(json['latitude']);
    final lng = _parseDouble(json['longitude']);
    
    // Enhanced debug logging for coordinates
    print('🔍 Station $stationId coordinate parsing:');
    print('   Raw latitude: ${json['latitude']} (type: ${json['latitude'].runtimeType})');
    print('   Raw longitude: ${json['longitude']} (type: ${json['longitude'].runtimeType})');
    print('   Parsed latitude: $lat');
    print('   Parsed longitude: $lng');
    
    if (lat == null || lng == null) {
      print('⚠️ Station $stationId has null coordinates: raw_lat=${json['latitude']}, raw_lng=${json['longitude']}');
    } else {
      print('✅ Station $stationId parsed coordinates: lat=$lat, lng=$lng');
    }

    return StationModel(
      id: stationId,
      nameEn: json['name_en'],
      nameAr: json['name_ar'],
      addressEn: json['address_en'],
      addressAr: json['address_ar'],
      latitude: lat,
      longitude: lng,
      status: json['status']?.toString() ?? (json['is_active'] == 1 ? 'Available' : 'Unavailable'),
      chargingPoints: chargingPoints,
      image: json['image']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name_en': nameEn,
        'name_ar': nameAr,
        'address_en': addressEn,
        'address_ar': addressAr,
        'latitude': latitude,
        'longitude': longitude,
        'status': status,
        'charging_points': {
          for (var cp in chargingPoints!) cp.serial: cp.toJson(),
        },
        'image': image,
      };

  @override
  LatLng get location => LatLng(latitude ?? 0.0, longitude ?? 0.0);

  String getName() => StorageClient().isAr() ? (nameAr ?? 'Unknown Station') : (nameEn ?? 'Unknown Station');

  String getAddress() => StorageClient().isAr() ? (addressAr ?? 'Address not available') : (addressEn ?? 'Address not available');

  int getTotalConnectors() {
    return (chargingPoints ?? []).fold(
      0,
      (sum, cp) => sum + (cp.connectors?.length ?? 0),
    );
  }

  String getChargingPowerText() {
    final powers = (chargingPoints ?? [])
        .expand((cp) => cp.connectors ?? [])
        .map((connector) => connector.chargePower)
        .toSet() // remove duplicates
        .toList()
      ..sort(); // optional: sort numerically

    return powers.join('-');
  }

  final _available = 'Available';
  final _inUse = 'InUse';
  final _unavailable = 'Unavailable';

  StationStatus getStationStatus() {
    if (status == _available) {
      return StationStatus.available;
    } else if (status == _unavailable) {
      return StationStatus.unavailable;
    } else if (status == _inUse) {
      return StationStatus.inUse;
    } else {
      return StationStatus.area;
    }
  }

  bool hasDcConnectors() {
    return (chargingPoints ?? []).any((cp) => cp.connectors?.any((connector) => connector.isDc ?? false) ?? false);
  }
}
