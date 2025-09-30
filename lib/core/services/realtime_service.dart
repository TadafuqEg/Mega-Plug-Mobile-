import 'package:get/get.dart';
import 'package:megaplug/presentation/interface_controllers/realtime_controller.dart';
import 'package:megaplug/config/clients/websocket/websocket_service.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';

/// Service to manage WebSocket connection lifecycle
class RealtimeService {
  static RealtimeService? _instance;
  static RealtimeService get instance => _instance ??= RealtimeService._();
  
  RealtimeService._();
  
  bool _isInitialized = false;
  
  /// Initialize real-time services
  Future<void> initialize() async {
    if (_isInitialized) {
      AppLogger.logWithGetX('🔄 RealtimeService already initialized');
      return;
    }
    
    AppLogger.logWithGetX('🚀 Initializing RealtimeService');
    
    try {
      // Initialize RealtimeController
      if (!Get.isRegistered<RealtimeController>()) {
        Get.put(RealtimeController());
        AppLogger.logWithGetX('✅ RealtimeController registered');
      }
      
      // Connect to WebSocket
      await _connectWebSocket();
      
      _isInitialized = true;
      AppLogger.logWithGetX('✅ RealtimeService initialized successfully');
      
    } catch (e) {
      AppLogger.logWithGetX('❌ Failed to initialize RealtimeService: $e');
      rethrow;
    }
  }
  
  /// Connect to WebSocket
  Future<void> _connectWebSocket() async {
    AppLogger.logWithGetX('🔌 Connecting to WebSocket...');
    
    try {
      await WebSocketService.instance.connect();
      AppLogger.logWithGetX('✅ WebSocket connection initiated');
      
      // Wait a bit for connection to establish
      await Future.delayed(const Duration(seconds: 2));
      
      if (WebSocketService.instance.isConnected) {
        AppLogger.logWithGetX('✅ WebSocket connected successfully');
      } else {
        AppLogger.logWithGetX('⚠️ WebSocket connection pending');
      }
      
    } catch (e) {
      AppLogger.logWithGetX('❌ WebSocket connection failed: $e');
      rethrow;
    }
  }
  
  /// Disconnect from WebSocket
  Future<void> disconnect() async {
    AppLogger.logWithGetX('🔌 Disconnecting from WebSocket...');
    
    try {
      await WebSocketService.instance.disconnect();
      AppLogger.logWithGetX('✅ WebSocket disconnected');
      
      // Remove RealtimeController
      if (Get.isRegistered<RealtimeController>()) {
        Get.delete<RealtimeController>();
        AppLogger.logWithGetX('✅ RealtimeController removed');
      }
      
      _isInitialized = false;
      
    } catch (e) {
      AppLogger.logWithGetX('❌ Failed to disconnect WebSocket: $e');
    }
  }
  
  /// Subscribe to station updates
  Future<void> subscribeToStation(int stationId) async {
    if (!_isInitialized) {
      AppLogger.logWithGetX('❌ RealtimeService not initialized');
      return;
    }
    
    AppLogger.logWithGetX('📡 Subscribing to station: $stationId');
    
    try {
      final controller = Get.find<RealtimeController>();
      await controller.subscribeToStation(stationId);
      AppLogger.logWithGetX('✅ Subscribed to station: $stationId');
    } catch (e) {
      AppLogger.logWithGetX('❌ Failed to subscribe to station: $e');
    }
  }
  
  /// Unsubscribe from station updates
  Future<void> unsubscribeFromStation(int stationId) async {
    if (!_isInitialized) {
      AppLogger.logWithGetX('❌ RealtimeService not initialized');
      return;
    }
    
    AppLogger.logWithGetX('📡 Unsubscribing from station: $stationId');
    
    try {
      final controller = Get.find<RealtimeController>();
      await controller.unsubscribeFromStation(stationId);
      AppLogger.logWithGetX('✅ Unsubscribed from station: $stationId');
    } catch (e) {
      AppLogger.logWithGetX('❌ Failed to unsubscribe from station: $e');
    }
  }
  
  /// Start charging session
  Future<void> startCharging(String stationSerial, int connectorId) async {
    if (!_isInitialized) {
      AppLogger.logWithGetX('❌ RealtimeService not initialized');
      return;
    }
    
    AppLogger.logWithGetX('⚡ Starting charging session');
    AppLogger.logWithGetX('   Station: $stationSerial');
    AppLogger.logWithGetX('   Connector: $connectorId');
    
    try {
      final controller = Get.find<RealtimeController>();
      await controller.startCharging(stationSerial, connectorId);
      AppLogger.logWithGetX('✅ Charging start request sent');
    } catch (e) {
      AppLogger.logWithGetX('❌ Failed to start charging: $e');
      rethrow;
    }
  }
  
  /// Stop charging session
  Future<void> stopCharging(String sessionId) async {
    if (!_isInitialized) {
      AppLogger.logWithGetX('❌ RealtimeService not initialized');
      return;
    }
    
    AppLogger.logWithGetX('⏹️ Stopping charging session: $sessionId');
    
    try {
      final controller = Get.find<RealtimeController>();
      await controller.stopCharging(sessionId);
      AppLogger.logWithGetX('✅ Charging stop request sent');
    } catch (e) {
      AppLogger.logWithGetX('❌ Failed to stop charging: $e');
      rethrow;
    }
  }
  
  /// Get connection status
  bool get isConnected {
    return WebSocketService.instance.isConnected;
  }
  
  /// Get connection info
  Map<String, dynamic> getConnectionInfo() {
    return WebSocketService.instance.getConnectionInfo();
  }
  
  /// Check if service is initialized
  bool get isInitialized => _isInitialized;
}

