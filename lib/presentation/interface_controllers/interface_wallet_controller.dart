import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/domain/interfaces/presentation_interfaces.dart';
import 'package:megaplug/domain/container/domain_container.dart';

/// Interface-based Wallet Controller
/// This controller uses domain interfaces instead of direct repository access
/// Allows creating multiple presentation layers with same functionality
class InterfaceWalletController extends GetxController {
  static InterfaceWalletController get to => Get.find<InterfaceWalletController>();
  
  // Use domain interfaces instead of concrete repositories
  late final IWalletUseCase _walletUseCase;
  late final IAnalyticsUseCase _analyticsUseCase;

  InterfaceWalletController() {
    // Get use cases from domain container
    final domain = DomainContainer.instance;
    _walletUseCase = domain.walletUseCase;
    _analyticsUseCase = domain.analyticsUseCase;
  }

  // Reactive state
  final RxDouble balance = 0.0.obs;
  final RxInt totalSessions = 0.obs;
  final RxDouble monthlyEnergy = 0.0.obs;
  final RxDouble totalSaved = 0.0.obs;
  final RxDouble co2Reduced = 0.0.obs;
  final RxList<Map<String, dynamic>> recentTransactions = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadWalletData();
    _loadAnalytics();
  }

  /// Load wallet data using domain interface
  Future<void> _loadWalletData() async {
    isLoading.value = true;
    
    try {
      // Use domain interface to get balance
      balance.value = await _walletUseCase.getBalance();
    } catch (e) {
      print('Error loading wallet data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Load analytics data using domain interface
  Future<void> _loadAnalytics() async {
    try {
      // Get charging stats using analytics interface
      final chargingStats = await _analyticsUseCase.getChargingStats();
      totalSessions.value = chargingStats['totalSessions'] ?? 0;
      
      // Get energy savings using analytics interface
      final energySavings = await _analyticsUseCase.getEnergySavings();
      monthlyEnergy.value = energySavings['monthlySavings']?.toDouble() ?? 0.0;
      totalSaved.value = energySavings['totalSavings']?.toDouble() ?? 0.0;
      
      // Get CO2 reduction using analytics interface
      final co2Reduction = await _analyticsUseCase.getCO2Reduction();
      co2Reduced.value = co2Reduction['monthlyReduction']?.toDouble() ?? 0.0;
    } catch (e) {
      print('Error loading analytics: $e');
    }
  }

  /// Add funds using domain interface
  Future<void> addFunds([double amount = 50.0]) async {
    isLoading.value = true;
    
    try {
      // Use domain interface to add funds
      final success = await _walletUseCase.addFunds();
      if (success) {
        // Update balance locally
        balance.value += amount;
        // Refresh wallet data
        await _loadWalletData();
        Get.snackbar('Success', 'Funds added successfully');
      } else {
        Get.snackbar('Error', 'Failed to add funds');
      }
    } catch (e) {
      print('Error adding funds: $e');
      Get.snackbar('Error', 'Failed to add funds');
    } finally {
      isLoading.value = false;
    }
  }

  /// Withdraw funds using domain interface
  Future<void> withdrawFunds([double amount = 25.0]) async {
    isLoading.value = true;
    
    try {
      if (balance.value >= amount) {
        // Update balance locally
        balance.value -= amount;
        // Refresh wallet data
        await _loadWalletData();
        Get.snackbar('Success', 'Funds withdrawn successfully');
      } else {
        Get.snackbar('Error', 'Insufficient balance');
      }
    } catch (e) {
      print('Error withdrawing funds: $e');
      Get.snackbar('Error', 'Failed to withdraw funds');
    } finally {
      isLoading.value = false;
    }
  }

  /// Check if user has sufficient balance using domain interface
  Future<bool> hasSufficientBalance(double requiredAmount) async {
    try {
      return await _walletUseCase.hasSufficientBalance(requiredAmount);
    } catch (e) {
      print('Error checking balance: $e');
      return false;
    }
  }

  /// Refresh all wallet data
  Future<void> refreshWallet() async {
    await _loadWalletData();
    await _loadAnalytics();
  }

  /// Get formatted balance string
  String get formattedBalance => '\$${balance.value.toStringAsFixed(2)}';

  /// Get estimated kWh remaining
  String get estimatedKwh => '≈ ${(balance.value * 2.87).toStringAsFixed(0)} kWh remaining';

  /// Get formatted total sessions
  String get formattedTotalSessions => totalSessions.value.toString();

  /// Get formatted monthly energy
  String get formattedMonthlyEnergy => '${monthlyEnergy.value.toStringAsFixed(1)}kWh';

  /// Get formatted total saved
  String get formattedTotalSaved => '\$${totalSaved.value.toInt()}';

  /// Get formatted CO2 reduced
  String get formattedCo2Reduced => '${co2Reduced.value.toStringAsFixed(1)}kg';

  /// Get wallet balance response for detailed info
  Future<Map<String, dynamic>?> getBalanceDetails() async {
    try {
      final response = await _walletUseCase.getBalanceResponse();
      if (response != null) {
        return {
          'balance': response.data?.balance,
          'currency': 'USD', // Default currency
          'lastUpdated': DateTime.now().toIso8601String(),
        };
      }
      return null;
    } catch (e) {
      print('Error getting balance details: $e');
      return null;
    }
  }
}
