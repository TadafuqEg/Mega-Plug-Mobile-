// Domain layer interfaces for presentation layer interoperability
// These interfaces allow any presentation layer to work with the domain layer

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
import 'package:megaplug/data/api_responses/mysql_responses.dart';

/// Interface for station-related operations
/// Any presentation layer can implement this to work with stations
abstract class IStationUseCase {
  /// Get all stations with optional filtering
  Future<List<StationModel>> getStations({List<String>? ids});
  
  /// Search stations by query
  Future<List<StationModel>> searchStations(String query);
  
  /// Filter stations by criteria
  Future<List<StationModel>> filterStations({
    List<StatusFilterModel>? statusFilter,
    List<ConnectorTypeModel>? connectorTypesFilter,
    ChargePowerModel? chargePowerFilter,
  });
  
  /// Get station details by ID
  Future<StationDetailsResponse?> getStationDetails(String stationId);
  
  /// Get station filter options
  Future<StationFilterResponse?> getStationFilters();
  
  /// Listen to real-time station updates
  Stream<List<StationModel>> listenToStations({List<String>? ids});
}

/// Interface for wallet-related operations
/// Any presentation layer can implement this to work with wallet
abstract class IWalletUseCase {
  /// Get current wallet balance
  Future<double> getBalance();
  
  /// Add funds to wallet
  Future<bool> addFunds();
  
  /// Check if user has sufficient balance
  Future<bool> hasSufficientBalance(double amount);
  
  /// Get wallet balance response (for detailed info)
  Future<BalanceResponse?> getBalanceResponse();
}

/// Interface for charging-related operations
/// Any presentation layer can implement this to work with charging
abstract class IChargingUseCase {
  /// Check if user can start charging
  Future<bool> canStartCharging();
  
  /// Scan QR code for charging
  Future<ScanQrResponse?> scanQRCode(String qrCode);
  
  /// Start charging session
  Future<bool> startCharging(String serial, {String? connectorId});
  
  /// Stop charging session
  Future<bool> stopCharging(String transactionId, String serial);
  
  /// Get current transaction ID
  String? getCurrentTransactionId();
  
  /// Listen to charging session updates
  Stream<ChargingSessionData> listenToChargingSession(String transactionId);
  
  /// Check balance before charging
  Future<CheckBalanceResponse?> checkBalance();
}

/// Interface for user profile operations
/// Any presentation layer can implement this to work with user profile
abstract class IProfileUseCase {
  /// Get current user profile
  Future<UserModel?> getUserProfile();
  
  /// Update user profile
  Future<bool> updateProfile({
    required String name,
    required String email,
    required String phone,
  });
  
  /// Logout user
  Future<bool> logout();
  
  /// Delete user account
  Future<bool> deleteAccount({String? reason});
  
  /// Check if user is logged in
  bool isLoggedIn();
}

/// Interface for notification operations
/// Any presentation layer can implement this to work with notifications
abstract class INotificationUseCase {
  /// Get unread notification count
  Future<int> getUnreadNotificationCount();
  
  /// Listen to notification count updates
  Stream<int> listenToNotificationCount();
}

/// Interface for dashboard operations
/// Any presentation layer can implement this to work with dashboard data
abstract class IDashboardUseCase {
  /// Get dashboard statistics
  Future<Map<String, dynamic>> getDashboardStats();
  
  /// Get recent activity
  Future<List<Map<String, dynamic>>> getRecentActivity();
  
  /// Get nearby stations count
  Future<int> getNearbyStationsCount();
  
  /// Refresh all dashboard data
  Future<void> refreshDashboard();
}

/// Interface for UI state management
/// Any presentation layer can implement this for UI state
abstract class IUIStateUseCase {
  /// Get current UI version preference
  String? getUIVersion();
  
  /// Set UI version preference
  Future<void> setUIVersion(String version);
  
  /// Switch between UI versions
  Future<void> switchUIVersion(String version);
}

/// Interface for location services
/// Any presentation layer can implement this for location
abstract class ILocationUseCase {
  /// Get current user location
  Future<Map<String, double>?> getCurrentLocation();
  
  /// Calculate distance between two points
  double calculateDistance(
    double lat1, double lon1,
    double lat2, double lon2,
  );
  
  /// Get nearby stations within radius
  Future<List<StationModel>> getNearbyStations({
    required double latitude,
    required double longitude,
    double radiusKm = 10.0,
  });
}

/// Interface for analytics and statistics
/// Any presentation layer can implement this for analytics
abstract class IAnalyticsUseCase {
  /// Get user charging statistics
  Future<Map<String, dynamic>> getChargingStats();
  
  /// Get energy savings data
  Future<Map<String, dynamic>> getEnergySavings();
  
  /// Get CO2 reduction data
  Future<Map<String, dynamic>> getCO2Reduction();
  
  /// Get monthly usage data
  Future<Map<String, dynamic>> getMonthlyUsage();
}
