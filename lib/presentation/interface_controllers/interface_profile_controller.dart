import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/domain/interfaces/presentation_interfaces.dart';
import 'package:megaplug/domain/container/domain_container.dart';
import 'package:megaplug/domain/entities/api/user_model.dart';

/// Interface-based Profile Controller
/// This controller uses domain interfaces instead of direct repository access
/// Allows creating multiple presentation layers with same functionality
class InterfaceProfileController extends GetxController {
  static InterfaceProfileController get to => Get.find<InterfaceProfileController>();
  
  // Use domain interfaces instead of concrete repositories
  late final IProfileUseCase _profileUseCase;
  late final IAnalyticsUseCase _analyticsUseCase;
  late final IUIStateUseCase _uiStateUseCase;

  InterfaceProfileController() {
    // Get use cases from domain container
    final domain = DomainContainer.instance;
    _profileUseCase = domain.profileUseCase;
    _analyticsUseCase = domain.analyticsUseCase;
    _uiStateUseCase = domain.uiStateUseCase;
  }

  // Reactive state
  final Rx<UserModel?> userModel = Rx<UserModel?>(null);
  final RxInt totalSessions = 0.obs;
  final RxDouble totalEnergy = 0.0.obs;
  final RxDouble userRating = 4.8.obs;
  final RxBool isLoading = false.obs;
  final RxList<Map<String, dynamic>> menuItems = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserProfile();
    _initializeMenuItems();
  }

  /// Load user profile using domain interface
  Future<void> _loadUserProfile() async {
    isLoading.value = true;
    
    try {
      // Use domain interface to get user profile
      userModel.value = await _profileUseCase.getUserProfile();
      
      // Calculate user stats using analytics interface
      await _calculateUserStats();
    } catch (e) {
      print('Error loading user profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Public method to load user profile
  Future<void> loadUserProfile() async {
    await _loadUserProfile();
  }

  /// Calculate user statistics using domain interface
  Future<void> _calculateUserStats() async {
    try {
      // Get charging stats using analytics interface
      final chargingStats = await _analyticsUseCase.getChargingStats();
      totalSessions.value = chargingStats['totalSessions'] ?? 0;
      totalEnergy.value = chargingStats['totalEnergy']?.toDouble() ?? 0.0;
      userRating.value = 4.8; // This would come from reviews API
    } catch (e) {
      print('Error calculating user stats: $e');
    }
  }

  /// Initialize menu items
  void _initializeMenuItems() {
    menuItems.value = [
      {
        'title': 'Edit Profile',
        'subtitle': 'Update your personal information',
        'icon': Icons.person_outline,
        'color': const Color(0xFF6366F1),
        'action': () => _editProfile(),
      },
      {
        'title': 'Charging History',
        'subtitle': 'View your charging sessions',
        'icon': Icons.history,
        'color': const Color(0xFF10B981),
        'action': () => _viewChargingHistory(),
      },
      {
        'title': 'Payment Methods',
        'subtitle': 'Manage your payment options',
        'icon': Icons.payment,
        'color': const Color(0xFFF59E0B),
        'action': () => _managePaymentMethods(),
      },
      {
        'title': 'Notifications',
        'subtitle': 'Configure notification settings',
        'icon': Icons.notifications_outlined,
        'color': const Color(0xFF8B5CF6),
        'action': () => _configureNotifications(),
      },
      {
        'title': 'Help & Support',
        'subtitle': 'Get help and contact support',
        'icon': Icons.help_outline,
        'color': const Color(0xFF059669),
        'action': () => _showHelpSupport(),
      },
      {
        'title': 'Settings',
        'subtitle': 'App preferences and settings',
        'icon': Icons.settings,
        'color': const Color(0xFF6B7280),
        'action': () => _openSettings(),
      },
      {
        'title': 'About',
        'subtitle': 'App version and information',
        'icon': Icons.info_outline,
        'color': const Color(0xFF6B7280),
        'action': () => _showAbout(),
      },
      {
        'title': 'Logout',
        'subtitle': 'Sign out of your account',
        'icon': Icons.logout,
        'color': const Color(0xFFEF4444),
        'action': () => _logout(),
      },
    ];
  }

  /// Edit profile
  Future<void> _editProfile() async {
    Get.snackbar('Edit Profile', 'Edit profile functionality would be implemented here');
  }

  /// View charging history
  Future<void> _viewChargingHistory() async {
    Get.snackbar('Charging History', 'Charging history functionality would be implemented here');
  }

  /// Manage payment methods
  Future<void> _managePaymentMethods() async {
    Get.snackbar('Payment Methods', 'Payment methods functionality would be implemented here');
  }

  /// Configure notifications
  Future<void> _configureNotifications() async {
    Get.snackbar('Notifications', 'Notification settings functionality would be implemented here');
  }

  /// Show help and support
  Future<void> _showHelpSupport() async {
    Get.snackbar('Help & Support', 'Help and support functionality would be implemented here');
  }

  /// Open settings
  Future<void> _openSettings() async {
    Get.snackbar('Settings', 'Settings functionality would be implemented here');
  }

  /// Show about information
  Future<void> _showAbout() async {
    Get.snackbar('About', 'About information would be shown here');
  }

  /// Logout using domain interface
  Future<void> _logout() async {
    isLoading.value = true;
    
    try {
      // Use domain interface to logout
      final success = await _profileUseCase.logout();
      if (success) {
        Get.snackbar('Success', 'Logged out successfully');
        // Navigate to login screen
        Get.offAllNamed('/login');
      } else {
        Get.snackbar('Error', 'Failed to logout');
      }
    } catch (e) {
      print('Error during logout: $e');
      Get.snackbar('Error', 'Failed to logout');
    } finally {
      isLoading.value = false;
    }
  }

  /// Update profile using domain interface
  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    isLoading.value = true;
    
    try {
      // Use domain interface to update profile
      final success = await _profileUseCase.updateProfile(
        name: name,
        email: email,
        phone: phone,
      );
      
      if (success) {
        // Refresh profile data
        await _loadUserProfile();
        Get.snackbar('Success', 'Profile updated successfully');
      } else {
        Get.snackbar('Error', 'Failed to update profile');
      }
    } catch (e) {
      print('Error updating profile: $e');
      Get.snackbar('Error', 'Failed to update profile');
    } finally {
      isLoading.value = false;
    }
  }

  /// Delete account using domain interface
  Future<void> deleteAccount({String? reason}) async {
    isLoading.value = true;
    
    try {
      // Use domain interface to delete account
      final success = await _profileUseCase.deleteAccount(reason: reason);
      if (success) {
        Get.snackbar('Success', 'Account deleted successfully');
        // Navigate to login screen
        Get.offAllNamed('/login');
      } else {
        Get.snackbar('Error', 'Failed to delete account');
      }
    } catch (e) {
      print('Error deleting account: $e');
      Get.snackbar('Error', 'Failed to delete account');
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh profile data using domain interface
  Future<void> refreshProfile() async {
    await _loadUserProfile();
  }

  /// Switch UI version using domain interface
  Future<void> switchUIVersion(String version) async {
    try {
      await _uiStateUseCase.switchUIVersion(version);
      Get.snackbar('Success', 'UI version switched to $version');
    } catch (e) {
      print('Error switching UI version: $e');
      Get.snackbar('Error', 'Failed to switch UI version');
    }
  }

  /// Check if user is logged in using domain interface
  bool get isLoggedIn => _profileUseCase.isLoggedIn();

  /// Get user display name
  String get userDisplayName => userModel.value?.name ?? 'User';

  /// Get user email
  String get userEmail => userModel.value?.email ?? 'user@example.com';

  /// Get user profile image URL
  String get userProfileImageUrl => 
      'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=80&h=80&fit=crop&crop=face';

  /// Get membership status
  String get membershipStatus => 'Premium Member';

  /// Get formatted total sessions
  String get formattedTotalSessions => totalSessions.value.toString();

  /// Get formatted total energy
  String get formattedTotalEnergy => '${totalEnergy.value.toStringAsFixed(1)}kWh';

  /// Get formatted user rating
  String get formattedUserRating => userRating.value.toStringAsFixed(1);
}
