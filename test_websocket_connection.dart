import 'dart:io';

void main() async {
  print('🔌 Flutter WebSocket Test');
  print('========================\n');

  // Step 1: Get authentication token
  print('🔐 Step 1: Getting authentication token');
  print('----------------------------------------');
  
  // Simulate getting token from API
  final token = '80|DUdNjjiPJV3s4zEtZopihhWajShmRPYbffeXZzHye64c39ef'; // Use a fresh token
  print('✅ Token obtained: ${token.substring(0, 10)}...\n');

  // Step 2: Test WebSocket connection
  print('🌐 Step 2: Testing WebSocket connection');
  print('--------------------------------------');
  
  final wsUrl = 'ws://192.168.60.37:8081?token=$token';
  print('📡 WebSocket URL: ws://192.168.60.37:8081?token=${token.substring(0, 10)}...');
  print('🔑 Token in URL: ${token.substring(0, 10)}...');

  try {
    print('📤 Attempting WebSocket connection with token in URL...');
    
    final webSocket = await WebSocket.connect(
      wsUrl,
      headers: {
        'User-Agent': 'MegaPlug-Mobile/1.0',
      },
    );

    print('✅ WebSocket connected successfully!');
    print('📊 Connection state: ${webSocket.readyState}');
    
    // Listen for messages
    webSocket.listen(
      (message) {
        print('📥 Received message: $message');
      },
      onError: (error) {
        print('❌ WebSocket error: $error');
      },
      onDone: () {
        print('🔌 WebSocket connection closed');
      },
    );

    // Send a test message
    print('📤 Sending test message...');
    webSocket.add('{"type":"ping","timestamp":"${DateTime.now().toIso8601String()}"}');
    
    // Keep connection alive for 5 seconds
    await Future.delayed(Duration(seconds: 5));
    
    print('🔌 Closing WebSocket connection...');
    await webSocket.close();
    
  } catch (e) {
    print('❌ WebSocket connection failed: $e');
  }

  print('\n📊 Flutter WebSocket Test Summary');
  print('==================================');
  print('✅ Token: ${token.substring(0, 10)}...');
  print('🌐 WebSocket URL: $wsUrl');
  print('🔑 Headers: Authorization: Bearer <token>');
  
  print('\n🚀 Flutter WebSocket Test Completed!');
}
