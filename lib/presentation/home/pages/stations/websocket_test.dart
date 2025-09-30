import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/presentation/interface_controllers/realtime_controller.dart';
import 'package:megaplug/core/services/realtime_service.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';

/// Test WebSocket connection in the main stations screen
class WebSocketConnectionTest {
  static Future<void> testConnection() async {
    AppLogger.logWithGetX('🧪 Testing WebSocket connection in main stations screen');
    
    try {
      // Initialize RealtimeService
      await RealtimeService.instance.initialize();
      AppLogger.logWithGetX('✅ RealtimeService initialized');
      
      // Check if RealtimeController is registered
      if (Get.isRegistered<RealtimeController>()) {
        final controller = Get.find<RealtimeController>();
        AppLogger.logWithGetX('✅ RealtimeController found');
        
        // Check connection status
        final isConnected = controller.isConnected;
        AppLogger.logWithGetX('📊 WebSocket connection status: $isConnected');
        
        // Get connection info
        final connectionInfo = controller.getConnectionInfo();
        AppLogger.logWithGetX('📊 Connection info: $connectionInfo');
        
        if (isConnected) {
          AppLogger.logWithGetX('🎉 WebSocket is connected and ready!');
          
          // Test subscribing to a station
          await controller.subscribeToStation(1);
          AppLogger.logWithGetX('📡 Subscribed to station 1 for testing');
          
          // Wait a bit for any messages
          await Future.delayed(const Duration(seconds: 2));
          
          // Unsubscribe
          await controller.unsubscribeFromStation(1);
          AppLogger.logWithGetX('📡 Unsubscribed from station 1');
          
        } else {
          AppLogger.logWithGetX('⚠️ WebSocket is not connected');
        }
        
      } else {
        AppLogger.logWithGetX('❌ RealtimeController not found');
      }
      
    } catch (e) {
      AppLogger.logWithGetX('❌ WebSocket test failed: $e');
    }
  }
  
  /// Show WebSocket status in a dialog
  static void showStatusDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('WebSocket Status'),
        content: GetBuilder<RealtimeController>(
          init: RealtimeController(),
          builder: (controller) {
            final isConnected = controller.isConnected;
            final connectionInfo = controller.getConnectionInfo();
            
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Status: ${isConnected ? "Connected" : "Disconnected"}'),
                const SizedBox(height: 8),
                Text('Connection ID: ${connectionInfo['connectionId'] ?? 'None'}'),
                Text('URL: ${connectionInfo['url'] ?? 'None'}'),
                Text('Reconnect Attempts: ${connectionInfo['reconnectAttempts'] ?? 0}'),
                const SizedBox(height: 16),
                if (isConnected)
                  const Text('✅ WebSocket is working correctly!', 
                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))
                else
                  const Text('❌ WebSocket connection failed', 
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await testConnection();
            },
            child: const Text('Test Connection'),
          ),
        ],
      ),
    );
  }
}

