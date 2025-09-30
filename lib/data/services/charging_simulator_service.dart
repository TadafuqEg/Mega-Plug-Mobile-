import 'dart:math';
import 'package:megaplug/config/clients/api/api_client.dart';
import 'package:megaplug/config/clients/api/api_result.dart';
import 'package:megaplug/config/res.dart';
import 'package:megaplug/data/api_responses/simulator_responses.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';

class ChargingSimulatorService {
  /// Test simulator connection
  Future<ApiResult<SimulatorTestConnectionResponse>> testConnection() async {
    try {
      final response = await APIClient.instance.get(
        endPoint: Res.apiSimulatorTestConnection,
        fromJson: (json) => SimulatorTestConnectionResponse.fromJson(json),
      );

      AppLogger.logWithGetX('Simulator connection test completed');
      return response as ApiResult<SimulatorTestConnectionResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error testing simulator connection: $e');
      return ApiFailure('Failed to test simulator connection: $e');
    }
  }

  /// Get all available stations
  Future<ApiResult<SimulatorStationsResponse>> getStations() async {
    try {
      final response = await APIClient.instance.get(
        endPoint: Res.apiSimulatorStations,
        fromJson: (json) => SimulatorStationsResponse.fromJson(json),
      );

      AppLogger.logWithGetX('Simulator stations retrieved');
      return response as ApiResult<SimulatorStationsResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error getting simulator stations: $e');
      return ApiFailure('Failed to get simulator stations: $e');
    }
  }

  /// Get specific station details
  Future<ApiResult<SimulatorStationResponse>> getStation({
    required String stationId,
  }) async {
    try {
      final response = await APIClient.instance.get(
        endPoint: '${Res.apiSimulatorStation}?station_id=$stationId',
        fromJson: (json) => SimulatorStationResponse.fromJson(json),
      );

      AppLogger.logWithGetX('Simulator station retrieved: $stationId');
      return response as ApiResult<SimulatorStationResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error getting simulator station: $e');
      return ApiFailure('Failed to get simulator station: $e');
    }
  }

  /// Start a charging session simulation
  Future<ApiResult<SimulatorSessionResponse>> startSession({
    required String stationId,
    required int connectorId,
    required int userId,
    int? initialBattery,
    int? targetBattery,
    int? simulationSpeed,
  }) async {
    try {
      final response = await APIClient.instance.post(
        endPoint: Res.apiSimulatorSessionStart,
        fromJson: (json) => SimulatorSessionResponse.fromJson(json),
        requestBody: {
          'station_id': stationId,
          'connector_id': connectorId,
          'user_id': userId,
          if (initialBattery != null) 'initial_battery': initialBattery,
          if (targetBattery != null) 'target_battery': targetBattery,
          if (simulationSpeed != null) 'simulation_speed': simulationSpeed,
        },
      );

      AppLogger.logWithGetX('Simulator session started: ${stationId}_${connectorId}');
      return response as ApiResult<SimulatorSessionResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error starting simulator session: $e');
      return ApiFailure('Failed to start simulator session: $e');
    }
  }

  /// Stop a charging session
  Future<ApiResult<SimulatorSessionStatusResponse>> stopSession({
    required String sessionId,
  }) async {
    try {
      final response = await APIClient.instance.post(
        endPoint: Res.apiSimulatorSessionStop,
        fromJson: (json) => SimulatorSessionStatusResponse.fromJson(json),
        requestBody: {
          'session_id': sessionId,
        },
      );

      AppLogger.logWithGetX('Simulator session stopped: $sessionId');
      return response as ApiResult<SimulatorSessionStatusResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error stopping simulator session: $e');
      return ApiFailure('Failed to stop simulator session: $e');
    }
  }

  /// Get session status
  Future<ApiResult<SimulatorSessionStatusResponse>> getSessionStatus({
    required String sessionId,
  }) async {
    try {
      final response = await APIClient.instance.get(
        endPoint: '${Res.apiSimulatorSessionStatus}?session_id=$sessionId',
        fromJson: (json) => SimulatorSessionStatusResponse.fromJson(json),
      );

      AppLogger.logWithGetX('Simulator session status retrieved: $sessionId');
      return response as ApiResult<SimulatorSessionStatusResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error getting simulator session status: $e');
      return ApiFailure('Failed to get simulator session status: $e');
    }
  }

  /// Update session progress
  Future<ApiResult<SimulatorSessionStatusResponse>> updateSessionProgress({
    required String sessionId,
  }) async {
    try {
      final response = await APIClient.instance.post(
        endPoint: Res.apiSimulatorSessionUpdateProgress,
        fromJson: (json) => SimulatorSessionStatusResponse.fromJson(json),
        requestBody: {
          'session_id': sessionId,
        },
      );

      AppLogger.logWithGetX('Simulator session progress updated: $sessionId');
      return response as ApiResult<SimulatorSessionStatusResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error updating simulator session progress: $e');
      return ApiFailure('Failed to update simulator session progress: $e');
    }
  }

  /// Simulate custom charging session
  Future<ApiResult<SimulatorSessionResponse>> simulateCustomSession({
    required String stationId,
    required int connectorId,
    required int userId,
    required int initialBattery,
    required int targetBattery,
    int? simulationSpeed,
    bool? includeErrors,
  }) async {
    try {
      final response = await APIClient.instance.post(
        endPoint: Res.apiSimulatorSessionSimulateCustom,
        fromJson: (json) => SimulatorSessionResponse.fromJson(json),
        requestBody: {
          'station_id': stationId,
          'connector_id': connectorId,
          'user_id': userId,
          'initial_battery': initialBattery,
          'target_battery': targetBattery,
          if (simulationSpeed != null) 'simulation_speed': simulationSpeed,
          if (includeErrors != null) 'include_errors': includeErrors,
        },
      );

      AppLogger.logWithGetX('Custom simulator session started: ${stationId}_${connectorId}');
      return response as ApiResult<SimulatorSessionResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error starting custom simulator session: $e');
      return ApiFailure('Failed to start custom simulator session: $e');
    }
  }

  /// Get user sessions
  Future<ApiResult<List<Map<String, dynamic>>>> getUserSessions({
    required int userId,
  }) async {
    try {
      final response = await APIClient.instance.get(
        endPoint: '${Res.apiSimulatorUserSessions}?user_id=$userId',
        fromJson: (json) {
          if (json['success'] == true && json['data'] != null) {
            return json['data'] as List<Map<String, dynamic>>;
          }
          return <Map<String, dynamic>>[];
        },
      );

      AppLogger.logWithGetX('Simulator user sessions retrieved: $userId');
      return response as ApiResult<List<Map<String, dynamic>>>;
    } catch (e) {
      AppLogger.logWithGetX('Error getting simulator user sessions: $e');
      return ApiFailure('Failed to get simulator user sessions: $e');
    }
  }

  /// Get simulation statistics
  Future<ApiResult<SimulatorStatsResponse>> getSimulationStats() async {
    try {
      final response = await APIClient.instance.get(
        endPoint: Res.apiSimulatorStats,
        fromJson: (json) => SimulatorStatsResponse.fromJson(json),
      );

      AppLogger.logWithGetX('Simulator stats retrieved');
      return response as ApiResult<SimulatorStatsResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error getting simulator stats: $e');
      return ApiFailure('Failed to get simulator stats: $e');
    }
  }

  /// Reset simulation
  Future<ApiResult<Map<String, dynamic>>> resetSimulation() async {
    try {
      final response = await APIClient.instance.post(
        endPoint: Res.apiSimulatorReset,
        fromJson: (json) {
          return json as Map<String, dynamic>;
        },
        requestBody: {},
      );

      AppLogger.logWithGetX('Simulator reset completed');
      return response as ApiResult<Map<String, dynamic>>;
    } catch (e) {
      AppLogger.logWithGetX('Error resetting simulator: $e');
      return ApiFailure('Failed to reset simulator: $e');
    }
  }

  /// Start a realistic charging simulation for testing
  Future<ApiResult<SimulatorSessionResponse>> startRealisticSimulation({
    required String stationId,
    required int connectorId,
    required int userId,
  }) async {
    // Generate realistic parameters
    final initialBattery = _generateRealisticBatteryLevel();
    final targetBattery = _generateRealisticTargetBattery(initialBattery);
    final simulationSpeed = _generateRealisticSimulationSpeed();

    AppLogger.logWithGetX('Starting realistic simulation:');
    AppLogger.logWithGetX('  Station: $stationId');
    AppLogger.logWithGetX('  Connector: $connectorId');
    AppLogger.logWithGetX('  Initial Battery: $initialBattery%');
    AppLogger.logWithGetX('  Target Battery: $targetBattery%');
    AppLogger.logWithGetX('  Simulation Speed: ${simulationSpeed}x');

    return await simulateCustomSession(
      stationId: stationId,
      connectorId: connectorId,
      userId: userId,
      initialBattery: initialBattery,
      targetBattery: targetBattery,
      simulationSpeed: simulationSpeed,
      includeErrors: false,
    );
  }

  /// Generate realistic initial battery level
  int _generateRealisticBatteryLevel() {
    // Most EVs start charging between 10-40%
    final levels = [10, 15, 20, 25, 30, 35, 40];
    return levels[DateTime.now().millisecond % levels.length];
  }

  /// Generate realistic target battery level
  int _generateRealisticTargetBattery(int initialBattery) {
    // Target is usually 80-95% for most charging sessions
    final minTarget = max(80, initialBattery + 30);
    final maxTarget = min(95, initialBattery + 70);
    return minTarget + (DateTime.now().millisecond % (maxTarget - minTarget + 1));
  }

  /// Generate realistic simulation speed
  int _generateRealisticSimulationSpeed() {
    // Most tests use 1x-3x speed
    final speeds = [1, 2, 3];
    return speeds[DateTime.now().millisecond % speeds.length];
  }

  /// Monitor charging session with real-time updates
  Stream<Map<String, dynamic>> monitorChargingSession({
    required String sessionId,
    Duration updateInterval = const Duration(seconds: 2),
  }) async* {
    while (true) {
      try {
        final result = await getSessionStatus(sessionId: sessionId);
        
        if (result.isSuccess() && result.getData().data != null) {
          final sessionData = result.getData().data!;
          
          // Check if session is completed
          if (sessionData['status'] == 'completed') {
            yield sessionData;
            break;
          }
          
          yield sessionData;
        } else {
          AppLogger.logWithGetX('Error monitoring session: ${result.getError()}');
          break;
        }
        
        await Future.delayed(updateInterval);
      } catch (e) {
        AppLogger.logWithGetX('Exception monitoring session: $e');
        break;
      }
    }
  }

  /// Quick test simulation (for development)
  Future<ApiResult<SimulatorSessionResponse>> quickTest({
    required int userId,
  }) async {
    // Use the first available station and connector
    final stationsResult = await getStations();
    
    if (!stationsResult.isSuccess()) {
      return ApiFailure('Failed to get stations for quick test');
    }

    final stations = stationsResult.getData().data;
    if (stations == null || stations.isEmpty) {
      return ApiFailure('No stations available for quick test');
    }

    // Get first station
    final firstStationId = stations.keys.first;
    final station = stations[firstStationId];
    final connectors = station['connectors'] as Map<String, dynamic>;
    
    // Get first available connector
    String? firstConnectorId;
    for (final entry in connectors.entries) {
      if (entry.value['status'] == 'available') {
        firstConnectorId = entry.key;
        break;
      }
    }

    if (firstConnectorId == null) {
      return ApiFailure('No available connectors for quick test');
    }

    AppLogger.logWithGetX('Quick test: Using station $firstStationId, connector $firstConnectorId');

    return await startRealisticSimulation(
      stationId: firstStationId,
      connectorId: int.parse(firstConnectorId),
      userId: userId,
    );
  }
}
