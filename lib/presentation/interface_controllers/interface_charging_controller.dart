import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/domain/interfaces/presentation_interfaces.dart';
import 'package:megaplug/domain/container/domain_container.dart';

/// Interface-based Charging Controller
/// This controller uses domain interfaces instead of direct repository access
/// Allows creating multiple presentation layers with same functionality
class InterfaceChargingController extends GetxController {
  static InterfaceChargingController get to => Get.find<InterfaceChargingController>();
  
  // Use domain interfaces instead of concrete repositories
  late final IChargingUseCase _chargingUseCase;
  late final IAnalyticsUseCase _analyticsUseCase;

  InterfaceChargingController() {
    // Get use cases from domain container
    final domain = DomainContainer.instance;
    _chargingUseCase = domain.chargingUseCase;
    _analyticsUseCase = domain.analyticsUseCase;
  }

  // Reactive state
  final RxBool isCharging = false.obs;
  final RxDouble chargingProgress = 0.0.obs;
  final RxString sessionTime = '0:00'.obs;
  final RxDouble energyAdded = 0.0.obs;
  final RxDouble sessionCost = 0.0.obs;
  final RxDouble co2Saved = 0.0.obs;
  final RxBool canStartCharging = false.obs;
  final RxBool isLoading = false.obs;
  final RxString currentStation = ''.obs;
  final RxString currentConnector = ''.obs;

  // Charging session data
  String? _transactionId;

  @override
  void onInit() {
    super.onInit();
    _initializeChargingState();
    _listenToChargingUpdates();
  }

  /// Initialize charging state using domain interface
  void _initializeChargingState() {
    _transactionId = _chargingUseCase.getCurrentTransactionId();
    isCharging.value = _transactionId != null;
    
    if (isCharging.value) {
      _startChargingSimulation();
    }
  }

  /// Listen to charging updates using domain interface
  void _listenToChargingUpdates() {
    if (_transactionId != null) {
      _chargingUseCase.listenToChargingSession(_transactionId!).listen((sessionData) {
        // Update UI based on real charging session data
        _updateChargingProgress(sessionData);
      });
    }
  }

  /// Update charging progress from real session data
  void _updateChargingProgress(dynamic sessionData) {
    // This would update based on real charging session data
    // For now, we'll simulate the progress
    if (isCharging.value) {
      chargingProgress.value += 0.01;
      energyAdded.value = chargingProgress.value * 8.4;
      sessionCost.value = energyAdded.value * 1.5;
      co2Saved.value = energyAdded.value * 0.25;
      
      int minutes = (chargingProgress.value * 60).round();
      sessionTime.value = '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}';
    }
  }

  /// Check balance before starting charging using domain interface
  Future<void> checkBalance() async {
    isLoading.value = true;
    
    try {
      // Use domain interface to check if user can start charging
      canStartCharging.value = await _chargingUseCase.canStartCharging();
    } catch (e) {
      print('Error checking balance: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Start charging using domain interface
  Future<void> startCharging({String? stationId, String? connectorId}) async {
    if (!canStartCharging.value) {
      await checkBalance();
      return;
    }

    isLoading.value = true;
    
    try {
      // Use domain interface to start charging
      // This would typically involve QR scanning first
      final success = await _chargingUseCase.startCharging('serial', connectorId: connectorId);
      if (success) {
        _simulateChargingStart();
        Get.snackbar('Success', 'Charging started successfully');
      } else {
        Get.snackbar('Error', 'Failed to start charging');
      }
    } catch (e) {
      print('Error starting charging: $e');
      Get.snackbar('Error', 'Failed to start charging');
    } finally {
      isLoading.value = false;
    }
  }

  /// Stop charging using domain interface
  Future<void> stopCharging() async {
    isLoading.value = true;
    
    try {
      if (_transactionId != null) {
        // Use domain interface to stop charging
        final success = await _chargingUseCase.stopCharging(_transactionId!, 'serial');
        if (success) {
          _stopChargingSimulation();
          Get.snackbar('Success', 'Charging stopped successfully');
        } else {
          Get.snackbar('Error', 'Failed to stop charging');
        }
      }
    } catch (e) {
      print('Error stopping charging: $e');
      Get.snackbar('Error', 'Failed to stop charging');
    } finally {
      isLoading.value = false;
    }
  }

  /// Scan QR code for charging using domain interface
  Future<void> scanQRCode(String qrCode) async {
    isLoading.value = true;
    
    try {
      // Use domain interface to scan QR code
      final response = await _chargingUseCase.scanQRCode(qrCode);
      if (response != null) {
        currentStation.value = 'Station Name'; // Simplified for demo
        currentConnector.value = 'Connector 1'; // Simplified for demo
        Get.snackbar('Success', 'QR code scanned successfully');
      } else {
        Get.snackbar('Error', 'Failed to scan QR code');
      }
    } catch (e) {
      print('Error scanning QR code: $e');
      Get.snackbar('Error', 'Failed to scan QR code');
    } finally {
      isLoading.value = false;
    }
  }

  /// Simulate charging start (replace with actual QR scan/charging logic)
  void _simulateChargingStart() {
    _transactionId = 'sim_${DateTime.now().millisecondsSinceEpoch}';
    isCharging.value = true;
    _startChargingSimulation();
  }

  /// Start charging simulation
  void _startChargingSimulation() {
    chargingProgress.value = 0.0;
    energyAdded.value = 0.0;
    sessionCost.value = 0.0;
    co2Saved.value = 0.0;
    sessionTime.value = '0:00';
    
    _simulateChargingProgress();
  }

  /// Stop charging simulation
  void _stopChargingSimulation() {
    chargingProgress.value = 0.0;
    energyAdded.value = 0.0;
    sessionCost.value = 0.0;
    co2Saved.value = 0.0;
    sessionTime.value = '0:00';
    _transactionId = null;
  }

  /// Simulate charging progress
  void _simulateChargingProgress() {
    if (!isCharging.value) return;

    Future.delayed(const Duration(milliseconds: 100), () {
      if (isCharging.value && chargingProgress.value < 1.0) {
        chargingProgress.value += 0.01;
        
        // Update derived metrics
        energyAdded.value = chargingProgress.value * 8.4; // Simulate 8.4 kWh total
        sessionCost.value = energyAdded.value * 1.5; // Simulate $1.5 per kWh
        co2Saved.value = energyAdded.value * 0.25; // Simulate 0.25 kg CO2 per kWh
        
        // Update session time
        int minutes = (chargingProgress.value * 60).round();
        sessionTime.value = '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}';
        
        _simulateChargingProgress();
      }
    });
  }

  /// Get formatted session time
  String get formattedSessionTime => sessionTime.value;

  /// Get formatted energy added
  String get formattedEnergyAdded => '${energyAdded.value.toStringAsFixed(1)} kWh';

  /// Get formatted session cost
  String get formattedSessionCost => '\$${sessionCost.value.toStringAsFixed(2)}';

  /// Get formatted CO2 saved
  String get formattedCo2Saved => '${co2Saved.value.toStringAsFixed(1)} kg';

  /// Get battery percentage
  int get batteryPercentage => (chargingProgress.value * 100).round();

  /// Check if charging is active
  bool get isChargingActive => isCharging.value && chargingProgress.value > 0;

  /// Get current transaction ID
  String? get currentTransactionId => _transactionId;
}
