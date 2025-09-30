import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/config/clients/websocket/websocket_service.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';

class WebSocketLifecycleMonitor extends StatefulWidget {
  const WebSocketLifecycleMonitor({Key? key}) : super(key: key);

  @override
  State<WebSocketLifecycleMonitor> createState() => _WebSocketLifecycleMonitorState();
}

class _WebSocketLifecycleMonitorState extends State<WebSocketLifecycleMonitor> {
  final List<String> _lifecycleEvents = [];
  final ScrollController _scrollController = ScrollController();
  bool _isConnected = false;
  String? _connectionId;
  int _reconnectAttempts = 0;
  String _currentPhase = 'Not Started';

  @override
  void initState() {
    super.initState();
    _addLifecycleEvent('🚀 WebSocket Lifecycle Monitor initialized');
    _updateConnectionStatus();
    _setupWebSocketListeners();
  }

  void _addLifecycleEvent(String event) {
    final timestamp = DateTime.now().toIso8601String().substring(11, 19);
    setState(() {
      _lifecycleEvents.add('[$timestamp] $event');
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
    // Listen to all WebSocket messages for lifecycle events
    WebSocketService.instance.messageStream.listen((message) {
      final type = message['type'] as String?;
      switch (type) {
        case 'auth_response':
          _addLifecycleEvent('🔐 Authentication response received');
          break;
        case 'ping':
          _addLifecycleEvent('💓 Ping received');
          break;
        case 'pong':
          _addLifecycleEvent('💓 Pong received');
          break;
        default:
          _addLifecycleEvent('📨 Message: $type');
      }
    });

    // Listen to station status updates
    WebSocketService.instance.stationStatusStream.listen((data) {
      _addLifecycleEvent('🏢 Station status update received');
    });

    // Listen to session updates
    WebSocketService.instance.sessionUpdateStream.listen((data) {
      _addLifecycleEvent('⚡ Session update received');
    });

    // Listen to payment notifications
    WebSocketService.instance.paymentNotificationStream.listen((data) {
      _addLifecycleEvent('💳 Payment notification received');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WebSocket Lifecycle Monitor'),
        backgroundColor: _isConnected ? Colors.green : Colors.red,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _updateConnectionStatus,
          ),
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clearEvents,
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
                Text('Current Phase: $_currentPhase'),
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
          
          // Lifecycle Events Section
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
                        const Icon(Icons.timeline),
                        const SizedBox(width: 8),
                        const Text('WebSocket Lifecycle Events'),
                        const Spacer(),
                        Text('${_lifecycleEvents.length} events'),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _lifecycleEvents.isEmpty
                        ? const Center(
                            child: Text(
                              'No lifecycle events yet.\nConnect to WebSocket to see activity.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            itemCount: _lifecycleEvents.length,
                            itemBuilder: (context, index) {
                              final event = _lifecycleEvents[index];
                              Color eventColor = Colors.black;
                              
                              // Color code events by type
                              if (event.contains('🚀')) eventColor = Colors.blue;
                              else if (event.contains('✅')) eventColor = Colors.green;
                              else if (event.contains('❌')) eventColor = Colors.red;
                              else if (event.contains('🔐')) eventColor = Colors.orange;
                              else if (event.contains('💓')) eventColor = Colors.purple;
                              else if (event.contains('🔄')) eventColor = Colors.amber;
                              else if (event.contains('🔌')) eventColor = Colors.grey;
                              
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
                                  event,
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12,
                                    color: eventColor,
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
    _addLifecycleEvent('🚀 Manual connection initiated');
    await WebSocketService.instance.connect();
    _updateConnectionStatus();
  }

  void _disconnect() async {
    _addLifecycleEvent('🔌 Manual disconnection initiated');
    await WebSocketService.instance.disconnect();
    _updateConnectionStatus();
  }

  void _testConnection() {
    _addLifecycleEvent('🧪 Connection test initiated');
    WebSocketService.instance.logConnectionStatus();
    _updateConnectionStatus();
  }

  void _clearEvents() {
    setState(() {
      _lifecycleEvents.clear();
    });
    _addLifecycleEvent('🗑️ Lifecycle events cleared');
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}

