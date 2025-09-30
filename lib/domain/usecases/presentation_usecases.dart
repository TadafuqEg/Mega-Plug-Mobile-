// Concrete implementations of presentation interfaces
// These implementations use the existing repositories and domain logic

import 'package:megaplug/config/clients/api/api_result.dart';
import 'package:megaplug/data/api_responses/balance_response.dart';
import 'package:megaplug/data/api_responses/check_balance_response.dart';
import 'package:megaplug/data/api_responses/general_response.dart';
import 'package:megaplug/data/api_responses/scan_qr_response.dart';
import 'package:megaplug/data/api_responses/station_details_response.dart';
import 'package:megaplug/data/api_responses/station_filter_response.dart';
import 'package:megaplug/data/api_responses/station_search_response.dart';
import 'package:megaplug/data/api_responses/stations_filter_result_response.dart';
import 'package:megaplug/data/api_responses/unread_notifications_count_response.dart';
import 'package:megaplug/domain/entities/api/charge_power_model.dart';
import 'package:megaplug/domain/entities/api/connector_type_model.dart';
import 'package:megaplug/domain/entities/api/status_filter_model.dart';
import 'package:megaplug/domain/entities/api/user_model.dart';
import 'package:megaplug/domain/entities/station_model.dart';
import 'package:megaplug/domain/interfaces/presentation_interfaces.dart';
import 'package:megaplug/domain/repositories/charge_repo.dart';
import 'package:megaplug/domain/repositories/notifications_repo.dart';
import 'package:megaplug/domain/repositories/profile_repo.dart';
import 'package:megaplug/domain/repositories/stations_repo.dart';
import 'package:megaplug/domain/repositories/wallet_repo.dart';
import 'package:megaplug/data/repositories/stations_repo_mysql.dart';
import 'package:megaplug/data/repositories/wallet_repo.dart';
import 'package:megaplug/data/repositories/charge_repo.dart';
import 'package:megaplug/data/repositories/profile_repo.dart';
import 'package:megaplug/data/repositories/notifications_repo.dart';
import 'package:megaplug/data/api_responses/mysql_responses.dart';
import 'package:megaplug/config/clients/storage/storage_client.dart';
import 'package:geolocator/geolocator.dart';

/// Concrete implementation of station use case
class StationUseCase implements IStationUseCase {
  final StationsRepository _stationsRepository;
  
  StationUseCase(this._stationsRepository);

  @override
  Future<List<StationModel>> getStations({List<String>? ids}) async {
    try {
      print('🌐 StationUseCase: Getting stations from REST API...');
      
      // Use REST API directly instead of Firestore stream
      final result = await _stationsRepository.getStationsFromAPI(ids: ids);
      
      if (result.isSuccess()) {
        final responseData = result.getData();
        print('🔍 StationUseCase: Raw API response structure:');
        print('   Response keys: ${responseData.keys.toList()}');
        print('   Data type: ${responseData['data'].runtimeType}');
        
        final stationsData = responseData['data'] as List<dynamic>?;
        print('   Stations count: ${stationsData?.length ?? 0}');
        
        if (stationsData != null && stationsData.isNotEmpty) {
          print('   First station keys: ${(stationsData.first as Map<String, dynamic>).keys.toList()}');
          print('   First station sample: ${stationsData.first}');
          
          // Check coordinate fields specifically
          final firstStation = stationsData.first as Map<String, dynamic>;
          print('   First station coordinates: lat=${firstStation['latitude']}, lng=${firstStation['longitude']}');
          print('   First station coordinate types: lat=${firstStation['latitude'].runtimeType}, lng=${firstStation['longitude'].runtimeType}');
          
          // Check a few more stations
          for (int i = 0; i < stationsData.length && i < 5; i++) {
            final station = stationsData[i] as Map<String, dynamic>;
            print('   Station ${i + 1}: ${station['name_en']} - lat=${station['latitude']}, lng=${station['longitude']}');
          }
        }
        
        final stations = stationsData?.map((station) => 
          StationModel.fromJson(station as Map<String, dynamic>)
        ).toList() ?? [];
        
        print('✅ StationUseCase: Successfully loaded ${stations.length} stations from REST API');
        return stations;
      } else {
        print('❌ StationUseCase: Failed to get stations: ${result.getError()}');
        return [];
      }
    } catch (e) {
      print('❌ StationUseCase: Error getting stations: $e');
      return [];
    }
  }

  @override
  Future<List<StationModel>> searchStations(String query) async {
    try {
      final result = await _stationsRepository.searchForStations(query: query);
      if (result.isSuccess()) {
        final response = result.getData();
        // Convert search response to StationModel list
        return response.data?.map((station) => 
          StationModel.fromJson(station)
        ).toList() ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<StationModel>> filterStations({
    List<StatusFilterModel>? statusFilter,
    List<ConnectorTypeModel>? connectorTypesFilter,
    ChargePowerModel? chargePowerFilter,
  }) async {
    try {
      final result = await _stationsRepository.filterStations(
        statusFilter: statusFilter,
        connectorTypesFilter: connectorTypesFilter,
        chargePowerFilter: chargePowerFilter,
      );
      if (result.isSuccess()) {
        final response = result.getData();
        return response.data?.map((station) => 
          StationModel.fromJson(station)
        ).toList() ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  @override
  Future<StationDetailsResponse?> getStationDetails(String stationId) async {
    try {
      final result = await _stationsRepository.getStationById(stationId: stationId);
      if (result.isSuccess()) {
        return result.getData();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<StationFilterResponse?> getStationFilters() async {
    try {
      final result = await _stationsRepository.getStationFilter();
      if (result.isSuccess()) {
        return result.getData();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Stream<List<StationModel>> listenToStations({List<String>? ids}) {
    return _stationsRepository.listenToAllStations(ids: ids)
        .map((snapshot) => snapshot.docs.map((doc) => doc.data).toList());
  }
}

/// Concrete implementation of wallet use case
class WalletUseCase implements IWalletUseCase {
  final WalletRepository _walletRepository;
  
  WalletUseCase(this._walletRepository);

  @override
  Future<double> getBalance() async {
    try {
      final result = await _walletRepository.getBalance();
      if (result.isSuccess()) {
        final response = result.getData();
        return double.tryParse(response.data?.balance?.toString() ?? '0') ?? 0.0;
      }
      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  @override
  Future<bool> addFunds() async {
    try {
      final result = await _walletRepository.addBalance();
      return result.isSuccess();
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> hasSufficientBalance(double amount) async {
    final balance = await getBalance();
    return balance >= amount;
  }

  @override
  Future<BalanceResponse?> getBalanceResponse() async {
    try {
      final result = await _walletRepository.getBalance();
      if (result.isSuccess()) {
        return result.getData();
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}

/// Concrete implementation of charging use case
class ChargingUseCase implements IChargingUseCase {
  final ChargeRepository _chargeRepository;
  
  ChargingUseCase(this._chargeRepository);

  @override
  Future<bool> canStartCharging() async {
    try {
      final result = await _chargeRepository.checkBalance();
      return result.isSuccess();
    } catch (e) {
      return false;
    }
  }

  @override
  Future<ScanQrResponse?> scanQRCode(String qrCode) async {
    try {
      final result = await _chargeRepository.scanQr(qrCode: qrCode);
      if (result.isSuccess()) {
        return result.getData();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> startCharging(String serial, {String? connectorId}) async {
    try {
      final result = await _chargeRepository.startCharging(
        serial: serial,
        connectorId: connectorId,
      );
      return result.isSuccess();
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> stopCharging(String transactionId, String serial) async {
    try {
      final result = await _chargeRepository.stopCharging(
        transactionId: transactionId,
        serial: serial,
      );
      return result.isSuccess();
    } catch (e) {
      return false;
    }
  }

  @override
  String? getCurrentTransactionId() {
    return StorageClient().get(StorageClientKeys.transactionId);
  }

  @override
  Stream<ChargingSessionData> listenToChargingSession(String transactionId) {
    return _chargeRepository.listenToChargeSession(transactionId: transactionId);
  }

  @override
  Future<CheckBalanceResponse?> checkBalance() async {
    try {
      final result = await _chargeRepository.checkBalance();
      if (result.isSuccess()) {
        return result.getData();
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}

/// Concrete implementation of profile use case
class ProfileUseCase implements IProfileUseCase {
  final ProfileRepository _profileRepository;
  
  ProfileUseCase(this._profileRepository);

  @override
  Future<UserModel?> getUserProfile() async {
    try {
      final result = _profileRepository.getUserProfile();
      if (result.isSuccess()) {
        return result.getData();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    try {
      final result = await _profileRepository.editProfile(
        name: name,
        email: email,
        phone: phone,
      );
      return result.isSuccess();
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> logout() async {
    try {
      final result = await _profileRepository.logout();
      if (result.isSuccess()) {
        await StorageClient().signOut();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> deleteAccount({String? reason}) async {
    try {
      final result = await _profileRepository.deleteAccount(reason: reason);
      if (result.isSuccess()) {
        await StorageClient().signOut();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  @override
  bool isLoggedIn() {
    return StorageClient().isLogged();
  }
}

/// Concrete implementation of notification use case
class NotificationUseCase implements INotificationUseCase {
  final NotificationsRepository _notificationsRepository;
  
  NotificationUseCase(this._notificationsRepository);

  @override
  Future<int> getUnreadNotificationCount() async {
    try {
      final result = await _notificationsRepository.getUnreadCount();
      if (result.isSuccess()) {
        final response = result.getData();
        return response.data?.unreadCount?.toInt() ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  @override
  Stream<int> listenToNotificationCount() {
    // This would typically be a real-time stream
    // For now, we'll return a periodic stream
    return Stream.periodic(const Duration(seconds: 30))
        .asyncMap((_) => getUnreadNotificationCount());
  }
}

/// Concrete implementation of dashboard use case
class DashboardUseCase implements IDashboardUseCase {
  final IStationUseCase _stationUseCase;
  final IWalletUseCase _walletUseCase;
  final INotificationUseCase _notificationUseCase;
  
  DashboardUseCase(
    this._stationUseCase,
    this._walletUseCase,
    this._notificationUseCase,
  );

  @override
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final balance = await _walletUseCase.getBalance();
      final notificationCount = await _notificationUseCase.getUnreadNotificationCount();
      final nearbyStations = await getNearbyStationsCount();
      
      return {
        'balance': balance,
        'notificationCount': notificationCount,
        'nearbyStations': nearbyStations,
        'totalSessions': 47, // This would come from charging history
        'monthlyEnergy': 2.4, // This would come from monthly stats
        'co2Reduced': 1.2, // This would come from CO2 calculation
        'totalSaved': 89.0, // This would come from savings calculation
      };
    } catch (e) {
      return {
        'balance': 0.0,
        'notificationCount': 0,
        'nearbyStations': 0,
        'totalSessions': 0,
        'monthlyEnergy': 0.0,
        'co2Reduced': 0.0,
        'totalSaved': 0.0,
      };
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getRecentActivity() async {
    // This would typically come from charging history API
    return [
      {
        'title': 'Downtown Station',
        'subtitle': '2.4 kWh • 45 min',
        'time': '2 hours ago',
        'icon': 'location_on',
        'color': 0xFF6366F1,
      },
      {
        'title': 'Mall Charging Hub',
        'subtitle': '1.8 kWh • 32 min',
        'time': 'Yesterday',
        'icon': 'local_mall',
        'color': 0xFF8B5CF6,
      },
      {
        'title': 'Office Complex',
        'subtitle': '3.2 kWh • 58 min',
        'time': '2 days ago',
        'icon': 'business',
        'color': 0xFF10B981,
      },
    ];
  }

  @override
  Future<int> getNearbyStationsCount() async {
    try {
      final stations = await _stationUseCase.getStations();
      return stations.length;
    } catch (e) {
      return 0;
    }
  }

  @override
  Future<void> refreshDashboard() async {
    // Refresh all dashboard data
    await getDashboardStats();
    await getRecentActivity();
    await getNearbyStationsCount();
  }
}

/// Concrete implementation of UI state use case
class UIStateUseCase implements IUIStateUseCase {
  @override
  String? getUIVersion() {
    return StorageClient().getString(StorageClientKeys.uiVersion);
  }

  @override
  Future<void> setUIVersion(String version) async {
    await StorageClient().save(StorageClientKeys.uiVersion, version);
  }

  @override
  Future<void> switchUIVersion(String version) async {
    await setUIVersion(version);
  }
}

/// Concrete implementation of location use case
class LocationUseCase implements ILocationUseCase {
  @override
  Future<Map<String, double>?> getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
      };
    } catch (e) {
      return null;
    }
  }

  @override
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000; // Convert to km
  }

  @override
  Future<List<StationModel>> getNearbyStations({
    required double latitude,
    required double longitude,
    double radiusKm = 10.0,
  }) async {
    try {
      // Create a temporary station use case for this operation
      final stationUseCase = StationUseCase(StationsRepositoryImpl());
      final allStations = await stationUseCase.getStations();
      final nearbyStations = <StationModel>[];
      
      for (final station in allStations) {
        if (station.latitude != null && station.longitude != null) {
          final distance = calculateDistance(
            latitude, longitude,
            station.latitude!, station.longitude!,
          );
          if (distance <= radiusKm) {
            nearbyStations.add(station);
          }
        }
      }
      
      return nearbyStations;
    } catch (e) {
      return [];
    }
  }
}

/// Concrete implementation of analytics use case
class AnalyticsUseCase implements IAnalyticsUseCase {
  @override
  Future<Map<String, dynamic>> getChargingStats() async {
    // This would typically come from analytics API
    return {
      'totalSessions': 47,
      'totalEnergy': 125.6,
      'averageSessionTime': 45,
      'favoriteStation': 'Downtown Station',
    };
  }

  @override
  Future<Map<String, dynamic>> getEnergySavings() async {
    // This would typically come from analytics API
    return {
      'monthlySavings': 2.4,
      'totalSavings': 89.0,
      'savingsPercentage': 15.2,
    };
  }

  @override
  Future<Map<String, dynamic>> getCO2Reduction() async {
    // This would typically come from analytics API
    return {
      'monthlyReduction': 1.2,
      'totalReduction': 45.6,
      'equivalentTrees': 2.1,
    };
  }

  @override
  Future<Map<String, dynamic>> getMonthlyUsage() async {
    // This would typically come from analytics API
    return {
      'currentMonth': 2.4,
      'lastMonth': 2.1,
      'averageMonthly': 2.3,
      'peakUsage': 'Weekdays 9-11 AM',
    };
  }
}
