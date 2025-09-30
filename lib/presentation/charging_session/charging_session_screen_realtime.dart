import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/config/extension/space_extension.dart';
import 'package:megaplug/config/theme/color_extension.dart';
import 'package:megaplug/presentation/widgets/realtime_widgets.dart';
import 'package:megaplug/presentation/interface_controllers/realtime_controller.dart';
import 'package:megaplug/core/services/realtime_service.dart';

import '../../config/constants.dart';
import '../../config/res.dart';
import '../../data/api_responses/mysql_responses.dart';
import '../../widgets/app_widgets/app_modal_bottom_sheet.dart';
import '../../widgets/app_widgets/app_text.dart';
import '../home/components/home_appbar.dart';
import '../home/pages/charge/controller/charge_controller.dart';
import '../home/pages/profile/controller/profile_controller.dart';
import 'components/metric_cardView.dart';
import 'components/rounded_circle_painter.dart';
import 'components/stop_charging_view.dart';

class ChargingSessionScreenWithRealtime extends StatefulWidget {
  final String transactionId;

  const ChargingSessionScreenWithRealtime({super.key, required this.transactionId});

  @override
  State<ChargingSessionScreenWithRealtime> createState() => _ChargingSessionScreenWithRealtimeState();
}

class _ChargingSessionScreenWithRealtimeState extends State<ChargingSessionScreenWithRealtime> {
  RealtimeController? _realtimeController;
  
  @override
  void initState() {
    super.initState();
    ChargeController.to.setTransactionId(widget.transactionId);
    _initializeRealtimeController();
  }
  
  void _initializeRealtimeController() {
    if (Get.isRegistered<RealtimeController>()) {
      _realtimeController = Get.find<RealtimeController>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.kBackgroundColor,
      appBar: HomeAppbar(
        svgAssetPath: Res.homeAppBarBg,
        title: 'charging'.tr,
        showBackButton: true,
        actions: [
          // Real-time connection status in app bar
          if (_realtimeController != null)
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: RealtimeStatusIndicator(
                showConnectionStatus: true,
                showChargingProgress: true,
              ),
            ),
        ],
      ),
      body: GetBuilder<ChargeController>(
          id: ChargeController.chargingSessionControllerId,
          builder: (chargingController) {
            ChargingSessionData? chargingSessionModel =
                chargingController.chargingSessionModel;
            
            if (chargingSessionModel == null) {
              return Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator.adaptive(),
                  const SizedBox(height: 16),
                  Text('Loading charging session...'),
                ],
              );
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  // Real-time charging progress widget
                  if (_realtimeController?.isCharging == true)
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: RealtimeChargingProgressWidget(),
                    ),
                  
                  // Real-time balance widget
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: RealtimeBalanceWidget(),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Existing charging session content with real-time updates
                  _buildChargingContent(chargingController, chargingSessionModel),
                ],
              ),
            );
          }),
    );
  }
  
  Widget _buildChargingContent(ChargeController chargingController, ChargingSessionData chargingSessionModel) {
    return Column(
      children: [
        // Charging progress circle with real-time updates
        _buildChargingProgressCircle(chargingSessionModel),
        
        const SizedBox(height: 30),
        
        // Real-time metrics cards
        _buildRealtimeMetricsCards(chargingSessionModel),
        
        const SizedBox(height: 30),
        
        // Stop charging button
        _buildStopChargingButton(chargingController),
      ],
    );
  }
  
  Widget _buildChargingProgressCircle(ChargingSessionData chargingSessionModel) {
    // Get real-time progress if available
    double energyConsumed = chargingSessionModel.energyConsumed ?? 0.0;
    double currentCost = chargingSessionModel.cost ?? 0.0;
    
    if (_realtimeController != null) {
      final progress = _realtimeController!.getCurrentChargingProgress();
      if (progress != null) {
        energyConsumed = (progress['energy_consumed'] ?? 0.0).toDouble();
        currentCost = (progress['current_cost'] ?? 0.0).toDouble();
      }
    }
    
    return Container(
      height: 200,
      width: 200,
      child: CustomPaint(
        painter: RoundedCirclePainter(
          progress: energyConsumed / 100.0, // Assuming 100 kWh max
          strokeWidth: 8.0,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${energyConsumed.toStringAsFixed(1)} kWh',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '\$${currentCost.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
              if (_realtimeController?.isConnected == true)
                Icon(
                  Icons.sync,
                  color: Colors.green,
                  size: 16,
                ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildRealtimeMetricsCards(ChargingSessionData chargingSessionModel) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        children: [
          Expanded(
            child: MetricCardView(
              title: 'Energy Consumed',
              value: _getRealtimeEnergyConsumed(chargingSessionModel),
              unit: 'kWh',
              icon: Icons.battery_charging_full,
              isRealtime: _realtimeController?.isConnected == true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: MetricCardView(
              title: 'Current Cost',
              value: _getRealtimeCurrentCost(chargingSessionModel),
              unit: '\$',
              icon: Icons.attach_money,
              isRealtime: _realtimeController?.isConnected == true,
            ),
          ),
        ],
      ),
    );
  }
  
  String _getRealtimeEnergyConsumed(ChargingSessionData chargingSessionModel) {
    if (_realtimeController != null) {
      final progress = _realtimeController!.getCurrentChargingProgress();
      if (progress != null) {
        return (progress['energy_consumed'] ?? 0.0).toStringAsFixed(1);
      }
    }
    return (chargingSessionModel.energyConsumed ?? 0.0).toStringAsFixed(1);
  }
  
  String _getRealtimeCurrentCost(ChargingSessionData chargingSessionModel) {
    if (_realtimeController != null) {
      final progress = _realtimeController!.getCurrentChargingProgress();
      if (progress != null) {
        return (progress['current_cost'] ?? 0.0).toStringAsFixed(2);
      }
    }
    return (chargingSessionModel.cost ?? 0.0).toStringAsFixed(2);
  }
  
  Widget _buildStopChargingButton(ChargeController chargingController) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: () {
            _showStopChargingDialog(chargingController);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.stop,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Stop Charging',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_realtimeController?.isConnected == true) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.wifi,
                  color: Colors.white,
                  size: 16,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
  
  void _showStopChargingDialog(ChargeController chargingController) {
    AppModalBottomSheet.show(
      context: context,
      child: StopChargingView(
        onStopCharging: () async {
          // Stop charging via WebSocket if available
          if (_realtimeController != null && _realtimeController!.currentSessionId.isNotEmpty) {
            try {
              await RealtimeService.instance.stopCharging(_realtimeController!.currentSessionId);
            } catch (e) {
              print('Failed to stop charging via WebSocket: $e');
            }
          }
          
          // Also stop via existing controller
          chargingController.stopCharging();
        },
      ),
    );
  }
}

/// Enhanced MetricCardView with real-time indicator
class MetricCardViewWithRealtime extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final bool isRealtime;

  const MetricCardViewWithRealtime({
    Key? key,
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    this.isRealtime = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: Colors.blue,
                size: 20,
              ),
              const Spacer(),
              if (isRealtime)
                Icon(
                  Icons.sync,
                  color: Colors.green,
                  size: 16,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$value $unit',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

