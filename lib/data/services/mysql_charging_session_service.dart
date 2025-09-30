import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:megaplug/config/clients/api/api_client.dart';
import 'package:megaplug/config/clients/api/api_result.dart';
import 'package:megaplug/config/res.dart';
import 'package:megaplug/data/api_responses/mysql_responses.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';

class MysqlChargingSessionService {
  static const Duration _pollingInterval = Duration(seconds: 2);
  Timer? _pollingTimer;
  StreamController<ChargingSessionData>? _sessionController;
  String? _currentSessionId;

  /// Store charging session data in MySQL
  Future<ApiResult<MysqlChargingSessionResponse>> storeChargingSession({
    required String sessionId,
    required int userId,
    required int stationId,
    required int connectorId,
    required String status,
    double? energyConsumed,
    double? cost,
    int? duration,
    String? expiresAt,
  }) async {
    try {
      final response = await APIClient.instance.post(
        endPoint: Res.apiMysqlChargingSessionStore,
        fromJson: (json) => MysqlChargingSessionResponse.fromJson(json),
        requestBody: {
          'session_id': sessionId,
          'user_id': userId,
          'station_id': stationId,
          'connector_id': connectorId,
          'status': status,
          if (energyConsumed != null) 'energy_consumed': energyConsumed,
          if (cost != null) 'cost': cost,
          if (duration != null) 'duration': duration,
          if (expiresAt != null) 'expires_at': expiresAt,
        },
      );

      AppLogger.logWithGetX('Charging session stored: $sessionId');
      return response as ApiResult<MysqlChargingSessionResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error storing charging session: $e');
      return ApiFailure('Failed to store charging session: $e');
    }
  }

  /// Update charging session data
  Future<ApiResult<MysqlChargingSessionResponse>> updateChargingSession({
    required String sessionId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      final response = await APIClient.instance.post(
        endPoint: Res.apiMysqlChargingSessionUpdate,
        fromJson: (json) => MysqlChargingSessionResponse.fromJson(json),
        requestBody: {
          'session_id': sessionId,
          'updates': updates,
        },
      );

      AppLogger.logWithGetX('Charging session updated: $sessionId');
      return response as ApiResult<MysqlChargingSessionResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error updating charging session: $e');
      return ApiFailure('Failed to update charging session: $e');
    }
  }

  /// Get charging session data
  Future<ApiResult<MysqlChargingSessionResponse>> getChargingSession({
    required String sessionId,
  }) async {
    try {
      final response = await APIClient.instance.get(
        endPoint: '${Res.apiMysqlChargingSessionGet}?session_id=$sessionId',
        fromJson: (json) => MysqlChargingSessionResponse.fromJson(json),
      );

      AppLogger.logWithGetX('Charging session retrieved: $sessionId');
      return response as ApiResult<MysqlChargingSessionResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error getting charging session: $e');
      return ApiFailure('Failed to get charging session: $e');
    }
  }

  /// Get user's charging sessions
  Future<ApiResult<List<ChargingSessionData>>> getUserChargingSessions({
    required int userId,
  }) async {
    try {
      final response = await APIClient.instance.get(
        endPoint: '${Res.apiMysqlChargingSessionUserSessions}?user_id=$userId',
        fromJson: (json) {
          if (json['success'] == true && json['data'] != null) {
            return (json['data'] as List)
                .map((e) => ChargingSessionData.fromJson(e))
                .toList();
          }
          return <ChargingSessionData>[];
        },
      );

      AppLogger.logWithGetX('User charging sessions retrieved: $userId');
      return response;
    } catch (e) {
      AppLogger.logWithGetX('Error getting user charging sessions: $e');
      return ApiFailure('Failed to get user charging sessions: $e');
    }
  }

  /// Start real-time monitoring of charging session
  Stream<ChargingSessionData> listenToChargingSession({
    required String sessionId,
  }) {
    _currentSessionId = sessionId;
    _sessionController = StreamController<ChargingSessionData>.broadcast();

    // Start polling for updates
    _startPolling(sessionId);

    return _sessionController!.stream;
  }

  /// Stop real-time monitoring
  void stopListening() {
    _pollingTimer?.cancel();
    _sessionController?.close();
    _currentSessionId = null;
    _sessionController = null;
  }

  /// Start polling for session updates
  void _startPolling(String sessionId) {
    _pollingTimer = Timer.periodic(_pollingInterval, (timer) async {
      try {
        final result = await getChargingSession(sessionId: sessionId);
        
        if (result.isSuccess() && result.getData().data != null) {
          _sessionController?.add(result.getData().data!);
        } else if (result.isFailure()) {
          AppLogger.logWithGetX('Polling error: ${result.getError()}');
        }
      } catch (e) {
        AppLogger.logWithGetX('Polling exception: $e');
      }
    });
  }

  /// Store station status
  Future<ApiResult<MysqlStationStatusResponse>> storeStationStatus({
    required String stationId,
    required String status,
    List<Map<String, dynamic>>? connectors,
    String? expiresAt,
  }) async {
    try {
      final response = await APIClient.instance.post(
        endPoint: Res.apiMysqlStationStatusStore,
        fromJson: (json) => MysqlStationStatusResponse.fromJson(json),
        requestBody: {
          'station_id': stationId,
          'status': status,
          if (connectors != null) 'connectors': connectors,
          if (expiresAt != null) 'expires_at': expiresAt,
        },
      );

      AppLogger.logWithGetX('Station status stored: $stationId');
      return response as ApiResult<MysqlStationStatusResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error storing station status: $e');
      return ApiFailure('Failed to store station status: $e');
    }
  }

  /// Get station status
  Future<ApiResult<MysqlStationStatusResponse>> getStationStatus({
    required String stationId,
  }) async {
    try {
      final response = await APIClient.instance.get(
        endPoint: '${Res.apiMysqlStationStatusGet}?station_id=$stationId',
        fromJson: (json) => MysqlStationStatusResponse.fromJson(json),
      );

      AppLogger.logWithGetX('Station status retrieved: $stationId');
      return response as ApiResult<MysqlStationStatusResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error getting station status: $e');
      return ApiFailure('Failed to get station status: $e');
    }
  }

  /// Store user location
  Future<ApiResult<MysqlUserLocationResponse>> storeUserLocation({
    required String userId,
    required double latitude,
    required double longitude,
    double? accuracy,
    String? expiresAt,
  }) async {
    try {
      final response = await APIClient.instance.post(
        endPoint: Res.apiMysqlUserLocationStore,
        fromJson: (json) => MysqlUserLocationResponse.fromJson(json),
        requestBody: {
          'user_id': userId,
          'latitude': latitude,
          'longitude': longitude,
          if (accuracy != null) 'accuracy': accuracy,
          if (expiresAt != null) 'expires_at': expiresAt,
        },
      );

      AppLogger.logWithGetX('User location stored: $userId');
      return response as ApiResult<MysqlUserLocationResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error storing user location: $e');
      return ApiFailure('Failed to store user location: $e');
    }
  }

  /// Get user location
  Future<ApiResult<MysqlUserLocationResponse>> getUserLocation({
    required String userId,
  }) async {
    try {
      final response = await APIClient.instance.get(
        endPoint: '${Res.apiMysqlUserLocationGet}?user_id=$userId',
        fromJson: (json) => MysqlUserLocationResponse.fromJson(json),
      );

      AppLogger.logWithGetX('User location retrieved: $userId');
      return response as ApiResult<MysqlUserLocationResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error getting user location: $e');
      return ApiFailure('Failed to get user location: $e');
    }
  }

  /// Test MySQL connection
  Future<ApiResult<MysqlTestConnectionResponse>> testConnection() async {
    try {
      final response = await APIClient.instance.get(
        endPoint: Res.apiMysqlTestConnection,
        fromJson: (json) => MysqlTestConnectionResponse.fromJson(json),
      );

      AppLogger.logWithGetX('MySQL connection test completed');
      return response as ApiResult<MysqlTestConnectionResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error testing MySQL connection: $e');
      return ApiFailure('Failed to test MySQL connection: $e');
    }
  }

  /// Dispose resources
  void dispose() {
    stopListening();
  }
}
