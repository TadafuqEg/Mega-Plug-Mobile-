import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/config/clients/websocket/websocket_service.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';

class WebSocketDebugScreen extends StatefulWidget {
  const WebSocketDebugScreen({Key? key}) : super(key: key);

  @override
  State<WebSocketDebugScreen> createState() => _WebSocketDebugScreenState();
}

class _WebSocketDebugScreenState extends State<WebSocketDebugScreen> {
  final List<String> _logs = [];
  final ScrollController _scrollController = ScrollController();
  bool _isConnected = false;
  String? _connectionId;
  int _reconnectAttempts = 0;

  @override
  void initState() {
    super.initState();
    _addLog('🚀 WebSocket Debug Screen initialized');
    _updateConnectionStatus();
    _setupWebSocketListeners();
  }

  void _addLog(String message) {
    final timestamp = DateTime.now().toIso8601String().substring(11, 19);
    setState(() {
      _logs.add('[$timestamp] $message');
    });
    
    // Auto-scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _updateConnectionStatus() {
    final info = WebSocketService.instance.getConnectionInfo();
    setState(() {
      _isConnected = info['isConnected'] as bool;
      _connectionId = info['connectionId'] as String?;
      _reconnectAttempts = info['reconnectAttempts'] as int;
    });
  }

  void _setupWebSocketListeners() {
    // Listen to all WebSocket messages
    WebSocketService.instance.messageStream.listen((message) {
      _addLog('📨 Message: ${message['type']} - ${message.toString()}');
    });

    WebSocketService.instance.stationStatusStream.listen((data) {
      _addLog('🏢 Station Status: ${data.toString()}');
    });

    WebSocketService.instance.sessionUpdateStream.listen((data) {
      _addLog('⚡ Session Update: ${data.toString()}');
    });

    WebSocketService.instance.paymentNotificationStream.listen((data) {
      _addLog('💳 Payment Notification: ${data.toString()}');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WebSocket Debug'),
        backgroundColor: _isConnected ? Colors.green : Colors.red,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _updateConnectionStatus,
          ),
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clearLogs,
          ),
        ],
      ),
      body: Column(
        children: [
          // Connection Status Card
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _isConnected ? Colors.green.shade50 : Colors.red.shade50,
              border: Border.all(
                color: _isConnected ? Colors.green : Colors.red,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _isConnected ? Icons.wifi : Icons.wifi_off,
                      color: _isConnected ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isConnected ? 'Connected' : 'Disconnected',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _isConnected ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Connection ID: ${_connectionId ?? 'None'}'),
                Text('Reconnect Attempts: $_reconnectAttempts'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: _isConnected ? null : _connect,
                      child: const Text('Connect'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _isConnected ? _disconnect : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text('Disconnect'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _testConnection,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                      child: const Text('Test'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Logs Section
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.list_alt),
                        const SizedBox(width: 8),
                        const Text('WebSocket Logs'),
                        const Spacer(),
                        Text('${_logs.length} entries'),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _logs.isEmpty
                        ? const Center(
                            child: Text(
                              'No logs yet.\nConnect to WebSocket to see activity.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            itemCount: _logs.length,
                            itemBuilder: (context, index) {
                              final log = _logs[index];
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Colors.grey.shade200,
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  log,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _connect() async {
    _addLog('🚀 Attempting to connect...');
    await WebSocketService.instance.connect();
    _updateConnectionStatus();
  }

  void _disconnect() async {
    _addLog('🔌 Disconnecting...');
    await WebSocketService.instance.disconnect();
    _updateConnectionStatus();
  }

  void _testConnection() {
    _addLog('🧪 Testing WebSocket connection...');
    WebSocketService.instance.logConnectionStatus();
    _updateConnectionStatus();
  }

  void _clearLogs() {
    setState(() {
      _logs.clear();
    });
    _addLog('🗑️ Logs cleared');
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
