import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/domain/interfaces/presentation_interfaces.dart';
import 'package:megaplug/domain/container/domain_container.dart';

/// Interface-based Dashboard Controller
/// This controller uses domain interfaces instead of direct repository access
/// Allows creating multiple presentation layers with same functionality
class InterfaceDashboardController extends GetxController {
  static InterfaceDashboardController get to => Get.find<InterfaceDashboardController>();
  
  // Use domain interfaces instead of concrete repositories
  late final IDashboardUseCase _dashboardUseCase;
  late final INotificationUseCase _notificationUseCase;
  late final IStationUseCase _stationUseCase;
  late final IWalletUseCase _walletUseCase;
  late final IAnalyticsUseCase _analyticsUseCase;

  InterfaceDashboardController() {
    // Get use cases from domain container
    final domain = DomainContainer.instance;
    _dashboardUseCase = domain.dashboardUseCase;
    _notificationUseCase = domain.notificationUseCase;
    _stationUseCase = domain.stationUseCase;
    _walletUseCase = domain.walletUseCase;
    _analyticsUseCase = domain.analyticsUseCase;
  }

  // Reactive state
  final RxInt unreadNotificationsCount = 0.obs;
  final RxInt nearbyStationsCount = 0.obs;
  final RxDouble batteryLevel = 85.0.obs;
  final RxInt totalSessions = 0.obs;
  final RxDouble monthlyEnergy = 0.0.obs;
  final RxDouble co2Reduced = 0.0.obs;
  final RxDouble totalSaved = 0.0.obs;
  final RxDouble balance = 0.0.obs;
  final RxBool isLoading = false.obs;

  // Recent activity data
  final RxList<Map<String, dynamic>> recentActivity = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadDashboardData();
  }

  /// Load dashboard data using domain interfaces
  Future<void> _loadDashboardData() async {
    isLoading.value = true;
    
    try {
      // Load unread notifications count using interface
      await _loadUnreadNotificationsCount();
      
      // Load nearby stations count using interface
      await _loadNearbyStationsCount();
      
      // Load wallet balance using interface
      await _loadWalletBalance();
      
      // Get dashboard stats using interface
      final stats = await _dashboardUseCase.getDashboardStats();
      _updateStatsFromDomain(stats);
      
      // Load recent activity using interface
      await _loadRecentActivity();
    } catch (e) {
      print('Error loading dashboard data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Load unread notifications count using domain interface
  Future<void> _loadUnreadNotificationsCount() async {
    try {
      unreadNotificationsCount.value = await _notificationUseCase.getUnreadNotificationCount();
    } catch (e) {
      print('Error loading unread notifications count: $e');
    }
  }

  /// Load nearby stations count using domain interface
  Future<void> _loadNearbyStationsCount() async {
    try {
      final stations = await _stationUseCase.getStations();
      nearbyStationsCount.value = stations.length;
    } catch (e) {
      print('Error loading nearby stations count: $e');
    }
  }

  /// Load wallet balance using domain interface
  Future<void> _loadWalletBalance() async {
    try {
      balance.value = await _walletUseCase.getBalance();
    } catch (e) {
      print('Error loading wallet balance: $e');
    }
  }

  /// Update stats from domain data
  void _updateStatsFromDomain(Map<String, dynamic> stats) {
    totalSessions.value = stats['totalSessions'] ?? 0;
    monthlyEnergy.value = stats['monthlyEnergy']?.toDouble() ?? 0.0;
    co2Reduced.value = stats['co2Reduced']?.toDouble() ?? 0.0;
    totalSaved.value = stats['totalSaved']?.toDouble() ?? 0.0;
  }

  /// Load recent activity data using domain interface
  Future<void> _loadRecentActivity() async {
    try {
      final activity = await _dashboardUseCase.getRecentActivity();
      recentActivity.assignAll(activity);
    } catch (e) {
      print('Error loading recent activity: $e');
    }
  }

  /// Refresh dashboard data using domain interface
  Future<void> refreshDashboard() async {
    await _dashboardUseCase.refreshDashboard();
    await _loadDashboardData();
  }

  /// Navigate to stations
  void navigateToStations() {
    Get.snackbar('Navigation', 'Navigate to stations screen');
  }

  /// Navigate to wallet
  void navigateToWallet() {
    Get.snackbar('Navigation', 'Navigate to wallet screen');
  }

  /// Navigate to charging
  void navigateToCharging() {
    Get.snackbar('Navigation', 'Navigate to charging screen');
  }

  /// Navigate to profile
  void navigateToProfile() {
    Get.snackbar('Navigation', 'Navigate to profile screen');
  }

  /// Find stations
  void findStations() {
    navigateToStations();
  }

  /// Scan QR code
  void scanQRCode() {
    navigateToCharging();
  }

  /// Add funds
  void addFunds() {
    navigateToWallet();
  }

  /// Get formatted nearby stations count
  String get formattedNearbyStationsCount => '$nearbyStationsCount Stations Nearby';

  /// Get formatted battery level
  String get formattedBatteryLevel => '${batteryLevel.value.toInt()}% Battery';

  /// Get formatted total sessions
  String get formattedTotalSessions => totalSessions.value.toString();

  /// Get formatted monthly energy
  String get formattedMonthlyEnergy => '${monthlyEnergy.value.toStringAsFixed(1)}kWh';

  /// Get formatted CO2 reduced
  String get formattedCo2Reduced => '${co2Reduced.value.toStringAsFixed(1)}kg';

  /// Get formatted total saved
  String get formattedTotalSaved => '\$${totalSaved.value.toInt()}';

  /// Get formatted balance
  String get formattedBalance => '\$${balance.value.toStringAsFixed(2)}';

  /// Get welcome message
  String get welcomeMessage => 'Ready to power up your journey?';

  /// Check if user has notifications
  bool get hasNotifications => unreadNotificationsCount.value > 0;

  /// Get notification badge text
  String get notificationBadgeText => unreadNotificationsCount.value > 99 
      ? '99+' 
      : unreadNotificationsCount.value.toString();

  /// Get dashboard summary
  Map<String, dynamic> get dashboardSummary => {
    'notifications': unreadNotificationsCount.value,
    'stations': nearbyStationsCount.value,
    'balance': balance.value,
    'sessions': totalSessions.value,
    'energy': monthlyEnergy.value,
    'co2': co2Reduced.value,
    'saved': totalSaved.value,
  };
}
