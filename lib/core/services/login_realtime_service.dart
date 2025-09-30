import 'package:get/get.dart';
import 'package:megaplug/core/services/realtime_service.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';

/// Service to handle login and WebSocket initialization
class LoginWithRealtimeService {
  static LoginWithRealtimeService? _instance;
  static LoginWithRealtimeService get instance => _instance ??= LoginWithRealtimeService._();
  
  LoginWithRealtimeService._();
  
  /// Handle successful login and initialize real-time services
  Future<void> onLoginSuccess() async {
    AppLogger.logWithGetX('🚀 Login successful, initializing real-time services...');
    
    try {
      // Initialize real-time services
      await RealtimeService.instance.initialize();
      AppLogger.logWithGetX('✅ Real-time services initialized successfully');
      
      // Show success message
      Get.snackbar(
        'Login Successful',
        'Real-time updates enabled',
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      
    } catch (e) {
      AppLogger.logWithGetX('❌ Failed to initialize real-time services: $e');
      
      // Show warning but don't block login
      Get.snackbar(
        'Login Successful',
        'Real-time updates unavailable',
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }
  
  /// Handle logout and cleanup real-time services
  Future<void> onLogout() async {
    AppLogger.logWithGetX('🚪 Logging out, cleaning up real-time services...');
    
    try {
      await RealtimeService.instance.disconnect();
      AppLogger.logWithGetX('✅ Real-time services cleaned up successfully');
    } catch (e) {
      AppLogger.logWithGetX('❌ Failed to cleanup real-time services: $e');
    }
  }
  
  /// Check if real-time services are available
  bool get isRealtimeAvailable => RealtimeService.instance.isInitialized;
  
  /// Get connection status
  bool get isConnected => RealtimeService.instance.isConnected;
}

