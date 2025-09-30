import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:megaplug/config/clients/storage/storage_client.dart';
import 'package:megaplug/config/environment.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';
import 'package:megaplug/config/clients/api/api_client.dart';

/// HTTP Polling Service for Real-time Updates
/// 
/// This service provides real-time-like updates using HTTP polling as an alternative
/// to WebSocket connections. It's more reliable and compatible with Flutter.
class HttpPollingService {
  static HttpPollingService? _instance;
  static HttpPollingService get instance => _instance ??= HttpPollingService._();
  
  HttpPollingService._();

  Timer? _pollingTimer;
  bool _isPolling = false;
  Duration _pollingInterval = const Duration(seconds: 5);
  String? _lastUpdateTimestamp;

  // Stream controllers for different update types
  final StreamController<Map<String, dynamic>> _stationStatusController = 
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _connectorStatusController = 
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _chargingProgressController = 
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _balanceUpdateController = 
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _sessionUpdateController = 
      StreamController<Map<String, dynamic>>.broadcast();

  // Public streams
  Stream<Map<String, dynamic>> get stationStatusStream => _stationStatusController.stream;
  Stream<Map<String, dynamic>> get connectorStatusStream => _connectorStatusController.stream;
  Stream<Map<String, dynamic>> get chargingProgressStream => _chargingProgressController.stream;
  Stream<Map<String, dynamic>> get balanceUpdateStream => _balanceUpdateController.stream;
  Stream<Map<String, dynamic>> get sessionUpdateStream => _sessionUpdateController.stream;

  /// Start HTTP polling for real-time updates
  Future<void> startPolling() async {
    if (_isPolling) {
      AppLogger.logWithGetX('🔄 HTTP Polling already active');
      return;
    }

    AppLogger.logWithGetX('🚀 Starting HTTP Polling Service');
    AppLogger.logWithGetX('   Polling interval: ${_pollingInterval.inSeconds} seconds');

    _isPolling = true;
    _lastUpdateTimestamp = DateTime.now().toIso8601String();

    // Start immediate first poll
    await _performPoll();

    // Start periodic polling
    _pollingTimer = Timer.periodic(_pollingInterval, (timer) async {
      await _performPoll();
    });

    AppLogger.logWithGetX('✅ HTTP Polling Service started successfully');
  }

  /// Stop HTTP polling
  Future<void> stopPolling() async {
    if (!_isPolling) {
      AppLogger.logWithGetX('🔄 HTTP Polling already stopped');
      return;
    }

    AppLogger.logWithGetX('🛑 Stopping HTTP Polling Service');

    _pollingTimer?.cancel();
    _pollingTimer = null;
    _isPolling = false;

    AppLogger.logWithGetX('✅ HTTP Polling Service stopped');
  }

  /// Set polling interval
  void setPollingInterval(Duration interval) {
    _pollingInterval = interval;
    AppLogger.logWithGetX('⏱️ Polling interval updated to ${interval.inSeconds} seconds');
    
    // Restart polling with new interval if currently active
    if (_isPolling) {
      stopPolling().then((_) => startPolling());
    }
  }

  /// Perform a single polling request
  Future<void> _performPoll() async {
    try {
      AppLogger.logWithGetX('📡 Performing HTTP poll for real-time updates');

      // Get authentication token
      final token = StorageClient().apiToken();
      if (token == null || token.isEmpty) {
        AppLogger.logWithGetX('❌ No authentication token available for polling - skipping');
        return;
      }

      // Make HTTP request to get real-time updates
      final response = await APIClient.instance.get<List<dynamic>>(
        endPoint: 'mobile/realtime/updates',
        queryParameters: {
          'since': _lastUpdateTimestamp,
        },
        fromJson: (data) => data as List<dynamic>,
      );

      if (response.isSuccess()) {
        final data = response.getData();
        AppLogger.logWithGetX('📥 Received polling response: ${data.length} updates');

        // Process updates
        await _processUpdates(data);
        
        // Update timestamp
        _lastUpdateTimestamp = DateTime.now().toIso8601String();
        
        AppLogger.logWithGetX('✅ Polling completed successfully');
      } else {
        AppLogger.logWithGetX('❌ Polling failed: ${response.getError()}');
      }
    } catch (e) {
      AppLogger.logWithGetX('❌ Polling error: $e');
    }
  }

  /// Process received updates and route to appropriate streams
  Future<void> _processUpdates(List<dynamic> updates) async {
    for (final update in updates) {
      try {
        final updateData = update as Map<String, dynamic>;
        final updateType = updateData['type'] as String?;
        
        AppLogger.logWithGetX('📨 Processing update: $updateType');

        switch (updateType) {
          case 'station_status_update':
            AppLogger.logWithGetX('🏢 Routing station status update');
            _stationStatusController.add(updateData);
            break;
          case 'connector_status_update':
            AppLogger.logWithGetX('🔌 Routing connector status update');
            _connectorStatusController.add(updateData);
            break;
          case 'charging_progress':
            AppLogger.logWithGetX('💰 Routing charging progress update');
            _chargingProgressController.add(updateData);
            break;
          case 'balance_update':
            AppLogger.logWithGetX('💳 Routing balance update');
            _balanceUpdateController.add(updateData);
            break;
          case 'session_update':
          case 'charging_started':
          case 'charging_stopped':
            AppLogger.logWithGetX('⚡ Routing session update');
            _sessionUpdateController.add(updateData);
            break;
          default:
            AppLogger.logWithGetX('❓ Unknown update type: $updateType');
        }
      } catch (e) {
        AppLogger.logWithGetX('❌ Error processing update: $e');
      }
    }
  }

  /// Get current polling status
  Map<String, dynamic> getPollingStatus() {
    return {
      'isPolling': _isPolling,
      'pollingInterval': _pollingInterval.inSeconds,
      'lastUpdateTimestamp': _lastUpdateTimestamp,
    };
  }

  /// Dispose resources
  void dispose() {
    stopPolling();
    _stationStatusController.close();
    _connectorStatusController.close();
    _chargingProgressController.close();
    _balanceUpdateController.close();
    _sessionUpdateController.close();
  }
}

