import 'dart:async';
import 'package:get/get.dart';
import 'package:megaplug/core/services/http_polling_service.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';

/// Real-time Controller using HTTP Polling
/// 
/// This controller manages real-time updates using HTTP polling instead of WebSocket.
/// It provides the same interface as the WebSocket-based controller but uses
/// HTTP polling for better reliability and compatibility.
class RealtimeController extends GetxController {
  static const String realtimeControllerId = 'realtime_controller';
  
  // Reactive state variables
  final RxMap<int, String> _stationStatuses = <int, String>{}.obs;
  final RxMap<int, String> _connectorStatuses = <int, String>{}.obs;
  final RxMap<String, Map<String, dynamic>> _chargingProgress = <String, Map<String, dynamic>>{}.obs;
  final RxDouble _currentBalance = 0.0.obs;
  final RxString _currentSessionId = ''.obs;
  final RxBool _isCharging = false.obs;

  // Stream subscriptions
  StreamSubscription<Map<String, dynamic>>? _stationStatusSubscription;
  StreamSubscription<Map<String, dynamic>>? _connectorStatusSubscription;
  StreamSubscription<Map<String, dynamic>>? _chargingProgressSubscription;
  StreamSubscription<Map<String, dynamic>>? _balanceUpdateSubscription;
  StreamSubscription<Map<String, dynamic>>? _sessionUpdateSubscription;

  // Getters for reactive state
  Map<int, String> get stationStatuses => _stationStatuses;
  Map<int, String> get connectorStatuses => _connectorStatuses;
  Map<String, Map<String, dynamic>> get chargingProgress => _chargingProgress;
  double get currentBalance => _currentBalance.value;
  String get currentSessionId => _currentSessionId.value;
  bool get isCharging => _isCharging.value;

  @override
  void onInit() {
    super.onInit();
    AppLogger.logWithGetX('🚀 Initializing RealtimeController with HTTP Polling');
    _initializeHttpPollingListeners();
  }

  @override
  void onClose() {
    AppLogger.logWithGetX('🛑 Disposing RealtimeController');
    _cleanupSubscriptions();
    HttpPollingService.instance.dispose();
    super.onClose();
  }

  /// Initialize HTTP polling listeners
  void _initializeHttpPollingListeners() {
    AppLogger.logWithGetX('📡 Setting up HTTP polling listeners');

    // Listen to station status updates
    _stationStatusSubscription = HttpPollingService.instance.stationStatusStream.listen(
      _handleStationStatusUpdate,
      onError: (error) {
        AppLogger.logWithGetX('❌ Station status stream error: $error');
      },
    );

    // Listen to connector status updates
    _connectorStatusSubscription = HttpPollingService.instance.connectorStatusStream.listen(
      _handleConnectorStatusUpdate,
      onError: (error) {
        AppLogger.logWithGetX('❌ Connector status stream error: $error');
      },
    );

    // Listen to charging progress updates
    _chargingProgressSubscription = HttpPollingService.instance.chargingProgressStream.listen(
      _handleChargingProgressUpdate,
      onError: (error) {
        AppLogger.logWithGetX('❌ Charging progress stream error: $error');
      },
    );

    // Listen to balance updates
    _balanceUpdateSubscription = HttpPollingService.instance.balanceUpdateStream.listen(
      _handleBalanceUpdate,
      onError: (error) {
        AppLogger.logWithGetX('❌ Balance update stream error: $error');
      },
    );

    // Listen to session updates
    _sessionUpdateSubscription = HttpPollingService.instance.sessionUpdateStream.listen(
      _handleSessionUpdate,
      onError: (error) {
        AppLogger.logWithGetX('❌ Session update stream error: $error');
      },
    );

    AppLogger.logWithGetX('✅ HTTP polling listeners initialized');
  }

  /// Handle station status updates
  void _handleStationStatusUpdate(Map<String, dynamic> data) {
    try {
      final stationId = data['station_id'] as int?;
      final status = data['status'] as String?;
      
      if (stationId != null && status != null) {
        _stationStatuses[stationId] = status;
        AppLogger.logWithGetX('🏢 Station $stationId status updated to: $status');
        update([realtimeControllerId]);
      }
    } catch (e) {
      AppLogger.logWithGetX('❌ Error handling station status update: $e');
    }
  }

  /// Handle connector status updates
  void _handleConnectorStatusUpdate(Map<String, dynamic> data) {
    try {
      final connectorId = data['connector_id'] as int?;
      final status = data['status'] as String?;
      
      if (connectorId != null && status != null) {
        _connectorStatuses[connectorId] = status;
        AppLogger.logWithGetX('🔌 Connector $connectorId status updated to: $status');
        update([realtimeControllerId]);
      }
    } catch (e) {
      AppLogger.logWithGetX('❌ Error handling connector status update: $e');
    }
  }

  /// Handle charging progress updates
  void _handleChargingProgressUpdate(Map<String, dynamic> data) {
    try {
      final sessionId = data['session_id'] as String?;
      final progressData = data['data'] as Map<String, dynamic>?;
      
      if (sessionId != null && progressData != null) {
        _chargingProgress[sessionId] = progressData;
        AppLogger.logWithGetX('💰 Charging progress updated for session: $sessionId');
        update([realtimeControllerId]);
      }
    } catch (e) {
      AppLogger.logWithGetX('❌ Error handling charging progress update: $e');
    }
  }

  /// Handle balance updates
  void _handleBalanceUpdate(Map<String, dynamic> data) {
    try {
      final newBalance = data['new_balance'] as double?;
      
      if (newBalance != null) {
        _currentBalance.value = newBalance;
        AppLogger.logWithGetX('💳 Balance updated to: \$${newBalance.toStringAsFixed(2)}');
        update([realtimeControllerId]);
      }
    } catch (e) {
      AppLogger.logWithGetX('❌ Error handling balance update: $e');
    }
  }

  /// Handle session updates
  void _handleSessionUpdate(Map<String, dynamic> data) {
    try {
      final sessionId = data['session_id'] as String?;
      final sessionData = data['data'] as Map<String, dynamic>?;
      
      if (sessionId != null) {
        _currentSessionId.value = sessionId;
        
        if (sessionData != null) {
          // Update charging state based on session data
          final isChargingSession = data['type'] == 'charging_started' || 
                                   data['type'] == 'charging_progress';
          _isCharging.value = isChargingSession;
          
          AppLogger.logWithGetX('⚡ Session update: $sessionId (Charging: $isChargingSession)');
        }
        
        update([realtimeControllerId]);
      }
    } catch (e) {
      AppLogger.logWithGetX('❌ Error handling session update: $e');
    }
  }

  /// Start real-time updates
  Future<void> startRealtimeUpdates() async {
    AppLogger.logWithGetX('🚀 Starting real-time updates via HTTP polling');
    await HttpPollingService.instance.startPolling();
  }

  /// Stop real-time updates
  Future<void> stopRealtimeUpdates() async {
    AppLogger.logWithGetX('🛑 Stopping real-time updates');
    await HttpPollingService.instance.stopPolling();
  }

  /// Subscribe to station updates (for compatibility with WebSocket interface)
  void subscribeToStation(int stationId) {
    AppLogger.logWithGetX('📡 Subscribing to station updates: $stationId (HTTP polling mode)');
    // In HTTP polling mode, we don't need to explicitly subscribe to stations
    // The polling service will fetch all relevant updates
  }

  /// Unsubscribe from station updates (for compatibility with WebSocket interface)
  void unsubscribeFromStation(int stationId) {
    AppLogger.logWithGetX('📡 Unsubscribing from station updates: $stationId (HTTP polling mode)');
    // In HTTP polling mode, we don't need to explicitly unsubscribe
  }

  /// Start charging (for compatibility with WebSocket interface)
  Future<void> startCharging(int stationId, int connectorId) async {
    AppLogger.logWithGetX('⚡ Starting charging via HTTP API: Station $stationId, Connector $connectorId');
    // This would make an HTTP API call to start charging
    // Implementation depends on your API endpoints
  }

  /// Stop charging (for compatibility with WebSocket interface)
  Future<void> stopCharging(String sessionId) async {
    AppLogger.logWithGetX('⚡ Stopping charging via HTTP API: Session $sessionId');
    // This would make an HTTP API call to stop charging
    // Implementation depends on your API endpoints
  }

  /// Get polling status
  Map<String, dynamic> getPollingStatus() {
    return HttpPollingService.instance.getPollingStatus();
  }

  /// Set polling interval
  void setPollingInterval(Duration interval) {
    HttpPollingService.instance.setPollingInterval(interval);
  }

  /// Cleanup subscriptions
  void _cleanupSubscriptions() {
    _stationStatusSubscription?.cancel();
    _connectorStatusSubscription?.cancel();
    _chargingProgressSubscription?.cancel();
    _balanceUpdateSubscription?.cancel();
    _sessionUpdateSubscription?.cancel();
    
    _stationStatusSubscription = null;
    _connectorStatusSubscription = null;
    _chargingProgressSubscription = null;
    _balanceUpdateSubscription = null;
    _sessionUpdateSubscription = null;
  }
}

