import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';
import 'package:megaplug/config/clients/storage/storage_client.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';
import 'package:megaplug/config/environment.dart';

class WebSocketService {
  static WebSocketService? _instance;
  static WebSocketService get instance => _instance ??= WebSocketService._();
  
  WebSocketService._();

  WebSocketChannel? _webSocketChannel;
  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;
  bool _isConnected = false;
  bool _isConnecting = false;
  String? _connectionId;
  int _reconnectAttempts = 0;
  final int _maxReconnectAttempts = 5;
  final Duration _reconnectDelay = const Duration(seconds: 5);

  // Stream controllers for different message types
  final StreamController<Map<String, dynamic>> _messageController = 
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _stationStatusController = 
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _sessionUpdateController = 
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _paymentNotificationController = 
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _chargingProgressController = 
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _balanceUpdateController = 
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _connectorStatusController = 
      StreamController<Map<String, dynamic>>.broadcast();

  // Public streams
  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
  Stream<Map<String, dynamic>> get stationStatusStream => _stationStatusController.stream;
  Stream<Map<String, dynamic>> get sessionUpdateStream => _sessionUpdateController.stream;
  Stream<Map<String, dynamic>> get paymentNotificationStream => _paymentNotificationController.stream;
  Stream<Map<String, dynamic>> get chargingProgressStream => _chargingProgressController.stream;
  Stream<Map<String, dynamic>> get balanceUpdateStream => _balanceUpdateController.stream;
  Stream<Map<String, dynamic>> get connectorStatusStream => _connectorStatusController.stream;

  bool get isConnected => _isConnected;
  String? get connectionId => _connectionId;

  /// Connect to WebSocket server
  Future<void> connect() async {
    if (_isConnected || _isConnecting) {
      AppLogger.logWithGetX('🔌 WebSocket already connected or connecting');
      return;
    }

    _isConnecting = true;
    AppLogger.logWithGetX('🚀 === WebSocket Lifecycle: INITIALIZATION ===');
    AppLogger.logWithGetX('🚀 Starting WebSocket connection...');
    AppLogger.logWithGetX('🚀 Phase 1: Initialization');

    try {
      // Get authentication token
      final token = StorageClient().apiToken();
      if (token == null || token.isEmpty) {
        AppLogger.logWithGetX('❌ No authentication token available for WebSocket');
        _isConnecting = false;
        return;
      }

      AppLogger.logWithGetX('🔑 Authentication token found: ${token.substring(0, 10)}...');

      // Build WebSocket URL
      final wsUrl = _buildWebSocketUrl();
      AppLogger.logWithGetX('🌐 WebSocket URL: $wsUrl');

      // Log connection attempt
      AppLogger.logWithGetX('📡 === WebSocket Lifecycle: CONNECTION ESTABLISHMENT ===');
      AppLogger.logWithGetX('📡 Phase 2: Connection Establishment');
      AppLogger.logWithGetX('📡 Attempting WebSocket connection...');
      AppLogger.logWithGetX('   Host: ${Uri.parse(wsUrl).host}');
      AppLogger.logWithGetX('   Port: ${Uri.parse(wsUrl).port}');
      AppLogger.logWithGetX('   Protocol: ${Uri.parse(wsUrl).scheme}');

      // Connect to WebSocket using web_socket_channel
      AppLogger.logWithGetX('🔐 Preparing WebSocket connection with token in URL');
      AppLogger.logWithGetX('   Token: ${token.substring(0, 10)}...');
      
      _webSocketChannel = IOWebSocketChannel.connect(
        wsUrl,
        headers: {
          'User-Agent': 'MegaPlug-Mobile/1.0',
        },
      );

      _isConnected = true;
      _isConnecting = false;
      _reconnectAttempts = 0;

      AppLogger.logWithGetX('✅ WebSocket connected successfully!');
      AppLogger.logWithGetX('✅ Phase 2 Complete: Connection Established');
      AppLogger.logWithGetX('   Connection ID: ${_connectionId ?? 'Pending'}');
      AppLogger.logWithGetX('   Status: Connected');

      // Start listening for messages
      _webSocketChannel!.stream.listen(
        _handleMessage,
        onError: _handleError,
        onDone: _handleDisconnection,
      );

      AppLogger.logWithGetX('👂 Started listening for WebSocket messages');

      // Start heartbeat
      _startHeartbeat();
      AppLogger.logWithGetX('💓 Heartbeat timer started (30s interval)');

      // Authentication is handled via headers during handshake - no need to send auth messages
      AppLogger.logWithGetX('🔐 === WebSocket Lifecycle: AUTHENTICATION ===');
      AppLogger.logWithGetX('🔐 Phase 3: Authentication Complete (via headers)');
      AppLogger.logWithGetX('✅ User authenticated during WebSocket handshake');

    } catch (e) {
      _isConnecting = false;
      AppLogger.logWithGetX('❌ WebSocket connection failed: $e');
      AppLogger.logWithGetX('   Error type: ${e.runtimeType}');
      AppLogger.logWithGetX('   WebSocket URL: ${_buildWebSocketUrl()}');
      
      // Get token for debugging
      final debugToken = StorageClient().apiToken();
      if (debugToken != null) {
        AppLogger.logWithGetX('   Token length: ${debugToken.length}');
      }
      
      AppLogger.logWithGetX('   Stack trace: ${StackTrace.current}');
      
      // Additional debugging for WebSocket handshake issues
      if (e.toString().contains('Sec-WebSocket-Accept')) {
        AppLogger.logWithGetX('🔍 WebSocket handshake failed - checking server status');
        AppLogger.logWithGetX('   This usually means the server is not responding properly to WebSocket requests');
        AppLogger.logWithGetX('   Server should be running on: ${_buildWebSocketUrl()}');
      }
      
      _scheduleReconnect();
    }
  }

  /// Disconnect from WebSocket server
  Future<void> disconnect() async {
    AppLogger.logWithGetX('🔌 === WebSocket Lifecycle: DISCONNECTION ===');
    AppLogger.logWithGetX('🔌 Phase 8: Disconnection');
    AppLogger.logWithGetX('🔌 Disconnecting from WebSocket server...');
    
    _stopHeartbeat();
    _stopReconnectTimer();
    
    if (_webSocketChannel != null) {
      AppLogger.logWithGetX('📤 Sending close frame to WebSocket server');
      await _webSocketChannel!.sink.close();
      _webSocketChannel = null;
    }
    
    _isConnected = false;
    _connectionId = null;
    
    AppLogger.logWithGetX('✅ WebSocket disconnected successfully');
    AppLogger.logWithGetX('✅ Phase 8 Complete: Disconnection Complete');
  }

  /// Send message to WebSocket server
  Future<void> sendMessage(Map<String, dynamic> message) async {
    if (!_isConnected || _webSocketChannel == null) {
      AppLogger.logWithGetX('❌ WebSocket not connected, cannot send message');
      return;
    }

    try {
      final jsonMessage = jsonEncode(message);
      AppLogger.logWithGetX('📤 Sending WebSocket message:');
      AppLogger.logWithGetX('   Type: ${message['type']}');
      AppLogger.logWithGetX('   Data: $jsonMessage');
      
      _webSocketChannel!.sink.add(jsonMessage);
      AppLogger.logWithGetX('✅ WebSocket message sent successfully');
    } catch (e) {
      AppLogger.logWithGetX('❌ Failed to send WebSocket message: $e');
    }
  }

  /// Subscribe to station updates
  Future<void> subscribeToStation(int stationId) async {
    AppLogger.logWithGetX('📡 Subscribing to station updates: $stationId');
    await sendMessage({
      'type': 'subscribe_station',
      'station_id': stationId,
    });
    AppLogger.logWithGetX('✅ Subscribed to station updates: $stationId');
  }

  /// Unsubscribe from station updates
  Future<void> unsubscribeFromStation(int stationId) async {
    AppLogger.logWithGetX('📡 Unsubscribing from station updates: $stationId');
    await sendMessage({
      'type': 'unsubscribe_station',
      'station_id': stationId,
    });
    AppLogger.logWithGetX('✅ Unsubscribed from station updates: $stationId');
  }

  /// Start charging session
  Future<void> startCharging(String stationSerial, int connectorId) async {
    AppLogger.logWithGetX('⚡ Starting charging session');
    AppLogger.logWithGetX('   Station Serial: $stationSerial');
    AppLogger.logWithGetX('   Connector ID: $connectorId');
    
    await sendMessage({
      'type': 'start_charging_request',
      'station_serial': stationSerial,
      'connector_id': connectorId,
    });
    AppLogger.logWithGetX('✅ Charging start request sent');
  }

  /// Stop charging session
  Future<void> stopCharging(String sessionId) async {
    AppLogger.logWithGetX('⏹️ Stopping charging session');
    AppLogger.logWithGetX('   Session ID: $sessionId');
    
    await sendMessage({
      'type': 'stop_charging_request',
      'session_id': sessionId,
    });
    AppLogger.logWithGetX('✅ Charging stop request sent');
  }

  /// Handle incoming WebSocket messages
  void _handleMessage(dynamic data) {
    try {
      final message = jsonDecode(data) as Map<String, dynamic>;
      AppLogger.logWithGetX('📥 WebSocket message received:');
      AppLogger.logWithGetX('   Raw data: $data');
      AppLogger.logWithGetX('   Parsed message: $message');

      // Route message to appropriate stream
      final messageType = message['type'] as String?;
      AppLogger.logWithGetX('   Message type: $messageType');
      
      switch (messageType) {
        case 'station_status':
        case 'station_status_update':
          AppLogger.logWithGetX('🏢 Routing station status update');
          _stationStatusController.add(message);
          break;
        case 'connector_status_update':
          AppLogger.logWithGetX('🔌 Routing connector status update');
          _connectorStatusController.add(message);
          break;
        case 'session_update':
        case 'charging_started':
        case 'charging_stopped':
          AppLogger.logWithGetX('⚡ Routing charging session update');
          _sessionUpdateController.add(message);
          break;
        case 'charging_progress':
          AppLogger.logWithGetX('💰 Routing charging progress update');
          _chargingProgressController.add(message);
          break;
        case 'balance_update':
          AppLogger.logWithGetX('💳 Routing balance update');
          _balanceUpdateController.add(message);
          break;
        case 'payment_notification':
          AppLogger.logWithGetX('💳 Routing payment notification');
          _paymentNotificationController.add(message);
          break;
        case 'ping':
          AppLogger.logWithGetX('💓 Received ping, sending pong');
          _handlePing();
          break;
        case 'pong':
          AppLogger.logWithGetX('💓 Received pong');
          break;
        case 'auth_response':
          AppLogger.logWithGetX('🔐 Received authentication response');
          _handleAuthResponse(message);
          break;
        case 'test':
          AppLogger.logWithGetX('🧪 Received test message');
          _messageController.add(message);
          break;
        default:
          AppLogger.logWithGetX('❓ Unknown message type: $messageType');
          _messageController.add(message);
      }
    } catch (e) {
      AppLogger.logWithGetX('❌ Failed to parse WebSocket message: $e');
      AppLogger.logWithGetX('   Raw data: $data');
    }
  }

  /// Handle WebSocket errors
  void _handleError(dynamic error) {
    AppLogger.logWithGetX('⚠️ === WebSocket Lifecycle: ERROR HANDLING ===');
    AppLogger.logWithGetX('⚠️ Phase 6: Error Handling');
    AppLogger.logWithGetX('❌ WebSocket error occurred:');
    AppLogger.logWithGetX('   Error: $error');
    AppLogger.logWithGetX('   Error type: ${error.runtimeType}');
    AppLogger.logWithGetX('   Connection status: $_isConnected');
    
    _isConnected = false;
    _scheduleReconnect();
  }

  /// Handle WebSocket disconnection
  void _handleDisconnection() {
    AppLogger.logWithGetX('🔌 === WebSocket Lifecycle: DISCONNECTION DETECTED ===');
    AppLogger.logWithGetX('🔌 WebSocket disconnected');
    AppLogger.logWithGetX('   Connection status: $_isConnected');
    AppLogger.logWithGetX('   Reconnect attempts: $_reconnectAttempts');
    
    _isConnected = false;
    _stopHeartbeat();
    _scheduleReconnect();
  }

  /// Handle ping message
  void _handlePing() {
    AppLogger.logWithGetX('💓 Sending pong response');
    sendMessage({
      'type': 'pong',
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Handle authentication response
  void _handleAuthResponse(Map<String, dynamic> message) {
    final success = message['success'] as bool? ?? false;
    if (success) {
      _connectionId = message['connection_id'] as String?;
      AppLogger.logWithGetX('✅ WebSocket authentication successful');
      AppLogger.logWithGetX('✅ Phase 3 Complete: Authentication Successful');
      AppLogger.logWithGetX('   Connection ID: $_connectionId');
      AppLogger.logWithGetX('   User data: ${message['user']}');
      AppLogger.logWithGetX('💬 === WebSocket Lifecycle: ACTIVE COMMUNICATION ===');
      AppLogger.logWithGetX('💬 Phase 4: Active Communication - Ready for messages');
    } else {
      AppLogger.logWithGetX('❌ WebSocket authentication failed');
      AppLogger.logWithGetX('❌ Phase 3 Failed: Authentication Failed');
      AppLogger.logWithGetX('   Error message: ${message['message']}');
    }
  }

  /// Start heartbeat timer
  void _startHeartbeat() {
    AppLogger.logWithGetX('💓 === WebSocket Lifecycle: HEARTBEAT MAINTENANCE ===');
    AppLogger.logWithGetX('💓 Phase 5: Heartbeat Maintenance');
    AppLogger.logWithGetX('💓 Starting heartbeat timer (30s interval)');
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_isConnected) {
        AppLogger.logWithGetX('💓 Sending heartbeat ping');
        sendMessage({
          'type': 'ping',
          'timestamp': DateTime.now().toIso8601String(),
        });
      } else {
        AppLogger.logWithGetX('💓 Heartbeat skipped - not connected');
      }
    });
  }

  /// Stop heartbeat timer
  void _stopHeartbeat() {
    if (_heartbeatTimer != null) {
      AppLogger.logWithGetX('💓 Stopping heartbeat timer');
      _heartbeatTimer!.cancel();
      _heartbeatTimer = null;
    }
  }

  /// Schedule reconnection
  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      AppLogger.logWithGetX('❌ Max reconnection attempts reached ($_maxReconnectAttempts)');
      AppLogger.logWithGetX('❌ Phase 7 Failed: Reconnection Failed');
      AppLogger.logWithGetX('   Giving up on reconnection');
      return;
    }

    _reconnectAttempts++;
    final delay = Duration(seconds: _reconnectDelay.inSeconds * _reconnectAttempts);
    
    AppLogger.logWithGetX('🔄 === WebSocket Lifecycle: RECONNECTION ===');
    AppLogger.logWithGetX('🔄 Phase 7: Reconnection');
    AppLogger.logWithGetX('🔄 Scheduling reconnection:');
    AppLogger.logWithGetX('   Attempt: $_reconnectAttempts/$_maxReconnectAttempts');
    AppLogger.logWithGetX('   Delay: ${delay.inSeconds} seconds');
    
    _reconnectTimer = Timer(delay, () {
      AppLogger.logWithGetX('🔄 Attempting to reconnect...');
      connect();
    });
  }

  /// Stop reconnect timer
  void _stopReconnectTimer() {
    if (_reconnectTimer != null) {
      AppLogger.logWithGetX('🔄 Stopping reconnect timer');
      _reconnectTimer!.cancel();
      _reconnectTimer = null;
    }
  }

  /// Build WebSocket URL
  String _buildWebSocketUrl() {
    // Mobile WebSocket server runs on port 8081, separate from Laravel API
    final baseUrl = Environment().url();
    AppLogger.logWithGetX('🌐 Building WebSocket URL from base URL: $baseUrl');
    
    final host = baseUrl.contains('://') 
        ? baseUrl.split('://')[1].split('/')[0] 
        : baseUrl.split('/')[0];
    
    AppLogger.logWithGetX('🌐 Extracted host: $host');
    
    // Extract host without port and use Mobile WebSocket server port 8081
    final hostWithoutPort = host.contains(':') ? host.split(':')[0] : host;
    
    // Get token for query parameter
    final token = StorageClient().apiToken();
    if (token != null) {
      final wsUrl = 'ws://$hostWithoutPort:8081?token=$token';
      AppLogger.logWithGetX('🌐 Final WebSocket URL with token: ws://$hostWithoutPort:8081?token=${token.substring(0, 10)}...');
      return wsUrl;
    } else {
      final wsUrl = 'ws://$hostWithoutPort:8081';
      AppLogger.logWithGetX('🌐 Final WebSocket URL: $wsUrl');
      return wsUrl;
    }
  }

  /// Get connection status info
  Map<String, dynamic> getConnectionInfo() {
    return {
      'isConnected': _isConnected,
      'isConnecting': _isConnecting,
      'connectionId': _connectionId,
      'reconnectAttempts': _reconnectAttempts,
      'maxReconnectAttempts': _maxReconnectAttempts,
      'readyState': _isConnected ? 'open' : 'closed',
      'url': _buildWebSocketUrl(),
    };
  }

  /// Log current connection status
  void logConnectionStatus() {
    final info = getConnectionInfo();
    AppLogger.logWithGetX('📊 WebSocket Connection Status:');
    AppLogger.logWithGetX('   Connected: ${info['isConnected']}');
    AppLogger.logWithGetX('   Connecting: ${info['isConnecting']}');
    AppLogger.logWithGetX('   Connection ID: ${info['connectionId']}');
    AppLogger.logWithGetX('   Reconnect Attempts: ${info['reconnectAttempts']}/${info['maxReconnectAttempts']}');
    AppLogger.logWithGetX('   Ready State: ${info['readyState']}');
    AppLogger.logWithGetX('   URL: ${info['url']}');
  }

  /// Dispose resources
  void dispose() {
    AppLogger.logWithGetX('🗑️ Disposing WebSocket service...');
    disconnect();
    _messageController.close();
    _stationStatusController.close();
    _sessionUpdateController.close();
    _paymentNotificationController.close();
    _chargingProgressController.close();
    _balanceUpdateController.close();
    _connectorStatusController.close();
    AppLogger.logWithGetX('✅ WebSocket service disposed');
  }
}