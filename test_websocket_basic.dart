import 'dart:io';

void main() async {
  print('🔌 Flutter WebSocket Basic Test');
  print('===============================\n');

  const wsUrl = 'wss://echo.websocket.org';
  print('📡 WebSocket URL: $wsUrl');

  try {
    print('📤 Attempting basic WebSocket connection...');
    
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

    // Keep connection alive for 3 seconds
    await Future.delayed(Duration(seconds: 3));
    
    print('🔌 Closing WebSocket connection...');
    await webSocket.close();
    
  } catch (e) {
    print('❌ WebSocket connection failed: $e');
    print('   Error type: ${e.runtimeType}');
  }

  print('\n📊 Flutter WebSocket Basic Test Summary');
  print('========================================');
  print('🌐 WebSocket URL: $wsUrl');
  print('🔑 Headers: User-Agent only (no auth)');
  
  print('\n🚀 Flutter WebSocket Basic Test Completed!');
}
