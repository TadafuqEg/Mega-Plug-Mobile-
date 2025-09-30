import 'dart:io';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';

void main() async {
  print('🧪 Testing WebSocket with web_socket_channel library');
  
  // First, get a token by logging in
  final token = await _getAuthToken();
  if (token == null) {
    print('❌ Failed to get authentication token');
    return;
  }
  
  print('✅ Got token: ${token.substring(0, 10)}...');
  
  // Test WebSocket connection
  await _testWebSocketConnection(token);
}

Future<String?> _getAuthToken() async {
  try {
    final client = HttpClient();
    final request = await client.postUrl(Uri.parse('http://192.168.60.37:8000/api/v1/login'));
    request.headers.set('Content-Type', 'application/json');
    
    final loginData = {
      'username': 'ali@test.com',
      'password': 'password123',
    };
    
    request.write(jsonEncode(loginData));
    
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    
    print('📡 Login response status: ${response.statusCode}');
    print('📡 Login response body: $responseBody');
    
    if (response.statusCode == 200) {
      final data = jsonDecode(responseBody);
      return data['data']['access_token'];
    } else {
      print('❌ Login failed: ${response.statusCode}');
      print('Response: $responseBody');
      return null;
    }
  } catch (e) {
    print('❌ Login error: $e');
    return null;
  }
}

Future<void> _testWebSocketConnection(String token) async {
  try {
    print('🔌 Testing WebSocket connection with web_socket_channel...');
    
    final wsUrl = 'ws://192.168.60.37:8081?token=$token';
    print('   URL: $wsUrl');
    
    // Connect using web_socket_channel
    final channel = IOWebSocketChannel.connect(
      wsUrl,
      headers: {
        'User-Agent': 'MegaPlug-Mobile-Test/1.0',
      },
    );
    
    print('✅ WebSocket connected successfully!');
    
    // Listen for messages
    channel.stream.listen(
      (message) {
        print('📨 Received message: $message');
      },
      onError: (error) {
        print('❌ WebSocket error: $error');
      },
      onDone: () {
        print('🔌 WebSocket connection closed');
      },
    );
    
    // Send a test message
    await Future.delayed(Duration(seconds: 1));
    
    final testMessage = {
      'type': 'ping',
      'data': {'timestamp': DateTime.now().millisecondsSinceEpoch},
    };
    
    print('📤 Sending test message...');
    channel.sink.add(jsonEncode(testMessage));
    
    // Keep connection alive for a few seconds
    await Future.delayed(Duration(seconds: 5));
    
    print('🔌 Closing connection...');
    await channel.sink.close();
    
    print('✅ Test completed successfully!');
    
  } catch (e) {
    print('❌ WebSocket test failed: $e');
  }
}
