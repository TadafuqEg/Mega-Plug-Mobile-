import 'package:get/get.dart';
import 'package:megaplug/domain/container/domain_container.dart';
import 'package:megaplug/presentation/interface_controllers/interface_charging_controller.dart';
import 'package:megaplug/presentation/interface_controllers/interface_dashboard_controller.dart';
import 'package:megaplug/presentation/interface_controllers/interface_profile_controller.dart';
import 'package:megaplug/presentation/interface_controllers/interface_stations_controller.dart';
import 'package:megaplug/presentation/interface_controllers/interface_wallet_controller.dart';

/// Interface-based Binding
/// This binding registers controllers that use domain interfaces
/// Allows creating multiple presentation layers with same functionality
class InterfaceBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize the DomainContainer first
    DomainContainer.instance.initialize();
    
    // Register interface-based controllers
    // These controllers depend only on domain interfaces, not concrete implementations
    
    Get.lazyPut<InterfaceDashboardController>(
      () => InterfaceDashboardController(),
    );
    
    Get.lazyPut<InterfaceStationsController>(
      () => InterfaceStationsController(),
    );
    
    Get.lazyPut<InterfaceWalletController>(
      () => InterfaceWalletController(),
    );
    
    Get.lazyPut<InterfaceChargingController>(
      () => InterfaceChargingController(),
    );
    
    Get.lazyPut<InterfaceProfileController>(
      () => InterfaceProfileController(),
    );
  }
}
