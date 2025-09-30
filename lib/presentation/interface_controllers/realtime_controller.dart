import 'dart:async';
import 'package:get/get.dart';
import 'package:megaplug/config/clients/websocket/websocket_service.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';

/// Real-time controller for handling WebSocket updates in the mobile app
class RealtimeController extends GetxController {
  static RealtimeController get to => Get.find<RealtimeController>();
  
  // WebSocket service instance
  final WebSocketService _webSocketService = WebSocketService.instance;
  
  // Stream subscriptions
  StreamSubscription<Map<String, dynamic>>? _stationStatusSubscription;
  StreamSubscription<Map<String, dynamic>>? _connectorStatusSubscription;
  StreamSubscription<Map<String, dynamic>>? _chargingProgressSubscription;
  StreamSubscription<Map<String, dynamic>>? _balanceUpdateSubscription;
  StreamSubscription<Map<String, dynamic>>? _sessionUpdateSubscription;
  
  // Reactive state variables
  final RxMap<String, dynamic> _stationStatuses = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> _connectorStatuses = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> _chargingProgress = <String, dynamic>{}.obs;
  final RxDouble _currentBalance = 0.0.obs;
  final RxString _currentSessionId = ''.obs;
  final RxBool _isCharging = false.obs;
  
  // Getters for reactive state
  Map<String, dynamic> get stationStatuses => _stationStatuses;
  Map<String, dynamic> get connectorStatuses => _connectorStatuses;
  Map<String, dynamic> get chargingProgress => _chargingProgress;
  double get currentBalance => _currentBalance.value;
  String get currentSessionId => _currentSessionId.value;
  bool get isCharging => _isCharging.value;
  
  // Connection status
  final RxBool _isConnected = false.obs;
  bool get isConnected => _isConnected.value;
  
  @override
  void onInit() {
    super.onInit();
    AppLogger.logWithGetX('🚀 Initializing RealtimeController');
    _initializeWebSocketListeners();
    _checkConnectionStatus();
  }
  
  @override
  void onClose() {
    AppLogger.logWithGetX('🗑️ Disposing RealtimeController');
    _disposeSubscriptions();
    super.onClose();
  }
  
  /// Initialize WebSocket listeners
  void _initializeWebSocketListeners() {
    AppLogger.logWithGetX('👂 Setting up WebSocket listeners');
    
    // Station status updates
    _stationStatusSubscription = _webSocketService.stationStatusStream.listen(
      _handleStationStatusUpdate,
      onError: (error) {
        AppLogger.logWithGetX('❌ Station status stream error: $error');
      },
    );
    
    // Connector status updates
    _connectorStatusSubscription = _webSocketService.connectorStatusStream.listen(
      _handleConnectorStatusUpdate,
      onError: (error) {
        AppLogger.logWithGetX('❌ Connector status stream error: $error');
      },
    );
    
    // Charging progress updates
    _chargingProgressSubscription = _webSocketService.chargingProgressStream.listen(
      _handleChargingProgressUpdate,
      onError: (error) {
        AppLogger.logWithGetX('❌ Charging progress stream error: $error');
      },
    );
    
    // Balance updates
    _balanceUpdateSubscription = _webSocketService.balanceUpdateStream.listen(
      _handleBalanceUpdate,
      onError: (error) {
        AppLogger.logWithGetX('❌ Balance update stream error: $error');
      },
    );
    
    // Session updates (start/stop charging)
    _sessionUpdateSubscription = _webSocketService.sessionUpdateStream.listen(
      _handleSessionUpdate,
      onError: (error) {
        AppLogger.logWithGetX('❌ Session update stream error: $error');
      },
    );
    
    AppLogger.logWithGetX('✅ WebSocket listeners initialized');
  }
  
  /// Check WebSocket connection status
  void _checkConnectionStatus() {
    _isConnected.value = _webSocketService.isConnected;
    AppLogger.logWithGetX('📊 WebSocket connection status: $_isConnected');
  }
  
  /// Handle station status updates
  void _handleStationStatusUpdate(Map<String, dynamic> data) {
    AppLogger.logWithGetX('🏢 Station status update received');
    AppLogger.logWithGetX('   Data: $data');
    
    final stationId = data['station_id']?.toString() ?? 'unknown';
    final status = data['status']?.toString() ?? 'unknown';
    
    _stationStatuses[stationId] = {
      'status': status,
      'timestamp': data['timestamp'],
      'updated_at': DateTime.now().toIso8601String(),
    };
    
    AppLogger.logWithGetX('✅ Station $stationId status updated to: $status');
    
    // Trigger UI update
    _stationStatuses.refresh();
  }
  
  /// Handle connector status updates
  void _handleConnectorStatusUpdate(Map<String, dynamic> data) {
    AppLogger.logWithGetX('🔌 Connector status update received');
    AppLogger.logWithGetX('   Data: $data');
    
    final connectorId = data['connector_id']?.toString() ?? 'unknown';
    final status = data['status']?.toString() ?? 'unknown';
    
    _connectorStatuses[connectorId] = {
      'status': status,
      'timestamp': data['timestamp'],
      'updated_at': DateTime.now().toIso8601String(),
    };
    
    AppLogger.logWithGetX('✅ Connector $connectorId status updated to: $status');
    
    // Trigger UI update
    _connectorStatuses.refresh();
  }
  
  /// Handle charging progress updates
  void _handleChargingProgressUpdate(Map<String, dynamic> data) {
    AppLogger.logWithGetX('💰 Charging progress update received');
    AppLogger.logWithGetX('   Data: $data');
    
    final progressData = data['data'] as Map<String, dynamic>? ?? data;
    final sessionId = progressData['session_id']?.toString() ?? 'unknown';
    
    _chargingProgress[sessionId] = {
      'session_id': sessionId,
      'current_meter_value': progressData['current_meter_value'] ?? 0.0,
      'energy_consumed': progressData['energy_consumed'] ?? 0.0,
      'current_cost': progressData['current_cost'] ?? 0.0,
      'connector_id': progressData['connector_id'] ?? 0,
      'timestamp': progressData['timestamp'] ?? DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
    
    AppLogger.logWithGetX('✅ Charging progress updated for session: $sessionId');
    AppLogger.logWithGetX('   Cost: \$${progressData['current_cost']}');
    AppLogger.logWithGetX('   Energy: ${progressData['energy_consumed']} kWh');
    
    // Trigger UI update
    _chargingProgress.refresh();
  }
  
  /// Handle balance updates
  void _handleBalanceUpdate(Map<String, dynamic> data) {
    AppLogger.logWithGetX('💳 Balance update received');
    AppLogger.logWithGetX('   Data: $data');
    
    final balanceData = data['data'] as Map<String, dynamic>? ?? data;
    final newBalance = (balanceData['new_balance'] ?? 0.0).toDouble();
    final amountDeducted = (balanceData['amount_deducted'] ?? 0.0).toDouble();
    
    _currentBalance.value = newBalance;
    
    AppLogger.logWithGetX('✅ Balance updated');
    AppLogger.logWithGetX('   New Balance: \$${newBalance.toStringAsFixed(2)}');
    AppLogger.logWithGetX('   Amount Deducted: \$${amountDeducted.toStringAsFixed(2)}');
    
    // Show balance update notification
    Get.snackbar(
      'Balance Updated',
      'Amount deducted: \$${amountDeducted.toStringAsFixed(2)}\nNew balance: \$${newBalance.toStringAsFixed(2)}',
      duration: const Duration(seconds: 3),
    );
  }
  
  /// Handle session updates (start/stop charging)
  void _handleSessionUpdate(Map<String, dynamic> data) {
    AppLogger.logWithGetX('⚡ Session update received');
    AppLogger.logWithGetX('   Data: $data');
    
    final messageType = data['type']?.toString() ?? 'unknown';
    final sessionData = data['data'] as Map<String, dynamic>? ?? data;
    final sessionId = sessionData['session_id']?.toString() ?? 'unknown';
    
    switch (messageType) {
      case 'charging_started':
        _isCharging.value = true;
        _currentSessionId.value = sessionId;
        AppLogger.logWithGetX('✅ Charging session started: $sessionId');
        
        Get.snackbar(
          'Charging Started',
          'Charging session started successfully',
          duration: const Duration(seconds: 3),
        );
        break;
        
      case 'charging_stopped':
        _isCharging.value = false;
        _currentSessionId.value = '';
        AppLogger.logWithGetX('✅ Charging session stopped: $sessionId');
        
        final cost = (sessionData['cost'] ?? 0.0).toDouble();
        final energy = (sessionData['energy_consumed'] ?? 0.0).toDouble();
        
        Get.snackbar(
          'Charging Completed',
          'Session completed\nEnergy: ${energy.toStringAsFixed(2)} kWh\nCost: \$${cost.toStringAsFixed(2)}',
          duration: const Duration(seconds: 5),
        );
        break;
        
      default:
        AppLogger.logWithGetX('❓ Unknown session update type: $messageType');
    }
  }
  
  /// Connect to WebSocket
  Future<void> connect() async {
    AppLogger.logWithGetX('🔌 Connecting to WebSocket...');
    await _webSocketService.connect();
    _checkConnectionStatus();
  }
  
  /// Disconnect from WebSocket
  Future<void> disconnect() async {
    AppLogger.logWithGetX('🔌 Disconnecting from WebSocket...');
    await _webSocketService.disconnect();
    _checkConnectionStatus();
  }
  
  /// Subscribe to station updates
  Future<void> subscribeToStation(int stationId) async {
    AppLogger.logWithGetX('📡 Subscribing to station: $stationId');
    await _webSocketService.subscribeToStation(stationId);
  }
  
  /// Unsubscribe from station updates
  Future<void> unsubscribeFromStation(int stationId) async {
    AppLogger.logWithGetX('📡 Unsubscribing from station: $stationId');
    await _webSocketService.unsubscribeFromStation(stationId);
  }
  
  /// Start charging session
  Future<void> startCharging(String stationSerial, int connectorId) async {
    AppLogger.logWithGetX('⚡ Starting charging session');
    AppLogger.logWithGetX('   Station: $stationSerial');
    AppLogger.logWithGetX('   Connector: $connectorId');
    
    await _webSocketService.startCharging(stationSerial, connectorId);
  }
  
  /// Stop charging session
  Future<void> stopCharging(String sessionId) async {
    AppLogger.logWithGetX('⏹️ Stopping charging session: $sessionId');
    await _webSocketService.stopCharging(sessionId);
  }
  
  /// Get station status
  String? getStationStatus(int stationId) {
    final statusData = _stationStatuses[stationId.toString()];
    return statusData?['status']?.toString();
  }
  
  /// Get connector status
  String? getConnectorStatus(int connectorId) {
    final statusData = _connectorStatuses[connectorId.toString()];
    return statusData?['status']?.toString();
  }
  
  /// Get charging progress for current session
  Map<String, dynamic>? getCurrentChargingProgress() {
    if (_currentSessionId.value.isEmpty) return null;
    return _chargingProgress[_currentSessionId.value];
  }
  
  /// Check if station is available
  bool isStationAvailable(int stationId) {
    final status = getStationStatus(stationId);
    return status == 'Available';
  }
  
  /// Check if connector is available
  bool isConnectorAvailable(int connectorId) {
    final status = getConnectorStatus(connectorId);
    return status == 'Available';
  }
  
  /// Dispose all subscriptions
  void _disposeSubscriptions() {
    AppLogger.logWithGetX('🗑️ Disposing WebSocket subscriptions');
    
    _stationStatusSubscription?.cancel();
    _connectorStatusSubscription?.cancel();
    _chargingProgressSubscription?.cancel();
    _balanceUpdateSubscription?.cancel();
    _sessionUpdateSubscription?.cancel();
    
    AppLogger.logWithGetX('✅ WebSocket subscriptions disposed');
  }
  
  /// Get connection info
  Map<String, dynamic> getConnectionInfo() {
    return _webSocketService.getConnectionInfo();
  }
  
  /// Log connection status
  void logConnectionStatus() {
    _webSocketService.logConnectionStatus();
  }
}

