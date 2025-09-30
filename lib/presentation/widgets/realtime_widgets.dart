import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/presentation/interface_controllers/realtime_controller.dart';
import 'package:megaplug/config/extension/station_status.dart';

/// Real-time status indicator widget
class RealtimeStatusIndicator extends StatelessWidget {
  final int? stationId;
  final int? connectorId;
  final bool showConnectionStatus;
  final bool showChargingProgress;
  
  const RealtimeStatusIndicator({
    Key? key,
    this.stationId,
    this.connectorId,
    this.showConnectionStatus = true,
    this.showChargingProgress = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RealtimeController>(
      init: RealtimeController(),
      builder: (controller) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Connection status
            if (showConnectionStatus) _buildConnectionStatus(controller),
            
            // Station status
            if (stationId != null) _buildStationStatus(controller, stationId!),
            
            // Connector status
            if (connectorId != null) _buildConnectorStatus(controller, connectorId!),
            
            // Charging progress
            if (showChargingProgress && controller.isCharging) 
              _buildChargingProgress(controller),
          ],
        );
      },
    );
  }
  
  Widget _buildConnectionStatus(RealtimeController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: controller.isConnected ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            controller.isConnected ? Icons.wifi : Icons.wifi_off,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            controller.isConnected ? 'Connected' : 'Disconnected',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStationStatus(RealtimeController controller, int stationId) {
    final status = controller.getStationStatus(stationId);
    if (status == null) return const SizedBox.shrink();
    
    final statusColor = status.getStatusColor();
    final statusText = status.getStatusText();
    
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.ev_station,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            'Station: $statusText',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildConnectorStatus(RealtimeController controller, int connectorId) {
    final status = controller.getConnectorStatus(connectorId);
    if (status == null) return const SizedBox.shrink();
    
    final statusColor = status.getStatusColor();
    final statusText = status.getStatusText();
    
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.power,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            'Connector: $statusText',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildChargingProgress(RealtimeController controller) {
    final progress = controller.getCurrentChargingProgress();
    if (progress == null) return const SizedBox.shrink();
    
    final cost = (progress['current_cost'] ?? 0.0).toDouble();
    final energy = (progress['energy_consumed'] ?? 0.0).toDouble();
    
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.electric_bolt,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            '\$${cost.toStringAsFixed(2)} | ${energy.toStringAsFixed(1)} kWh',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Real-time balance widget
class RealtimeBalanceWidget extends StatelessWidget {
  const RealtimeBalanceWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RealtimeController>(
      init: RealtimeController(),
      builder: (controller) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Row(
            children: [
              Icon(
                Icons.account_balance_wallet,
                color: Colors.green.shade700,
                size: 24,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Wallet Balance',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '\$${controller.currentBalance.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              if (controller.isConnected)
                Icon(
                  Icons.sync,
                  color: Colors.green.shade700,
                  size: 16,
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Real-time charging progress widget
class RealtimeChargingProgressWidget extends StatelessWidget {
  const RealtimeChargingProgressWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RealtimeController>(
      init: RealtimeController(),
      builder: (controller) {
        if (!controller.isCharging) {
          return const SizedBox.shrink();
        }
        
        final progress = controller.getCurrentChargingProgress();
        if (progress == null) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.electric_bolt, color: Colors.blue),
                SizedBox(width: 12),
                Text('Charging in progress...'),
              ],
            ),
          );
        }
        
        final cost = (progress['current_cost'] ?? 0.0).toDouble();
        final energy = (progress['energy_consumed'] ?? 0.0).toDouble();
        final meterValue = (progress['current_meter_value'] ?? 0.0).toDouble();
        
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.electric_bolt,
                    color: Colors.blue.shade700,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Charging Session',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (controller.isConnected)
                    Icon(
                      Icons.sync,
                      color: Colors.blue.shade700,
                      size: 16,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildProgressItem(
                      'Cost',
                      '\$${cost.toStringAsFixed(2)}',
                      Icons.attach_money,
                    ),
                  ),
                  Expanded(
                    child: _buildProgressItem(
                      'Energy',
                      '${energy.toStringAsFixed(1)} kWh',
                      Icons.battery_charging_full,
                    ),
                  ),
                  Expanded(
                    child: _buildProgressItem(
                      'Meter',
                      '${meterValue.toStringAsFixed(1)} Wh',
                      Icons.speed,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildProgressItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.blue.shade700),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.blue.shade600,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.blue.shade700,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

/// Real-time station status widget
class RealtimeStationStatusWidget extends StatelessWidget {
  final int stationId;
  final String stationName;
  
  const RealtimeStationStatusWidget({
    Key? key,
    required this.stationId,
    required this.stationName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RealtimeController>(
      init: RealtimeController(),
      builder: (controller) {
        final status = controller.getStationStatus(stationId);
        final isAvailable = controller.isStationAvailable(stationId);
        
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isAvailable ? Colors.green.shade50 : Colors.red.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isAvailable ? Colors.green.shade200 : Colors.red.shade200,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.ev_station,
                color: isAvailable ? Colors.green.shade700 : Colors.red.shade700,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stationName,
                      style: TextStyle(
                        color: isAvailable ? Colors.green.shade700 : Colors.red.shade700,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      status?.getStatusText() ?? 'Unknown',
                      style: TextStyle(
                        color: isAvailable ? Colors.green.shade600 : Colors.red.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (controller.isConnected)
                Icon(
                  Icons.sync,
                  color: isAvailable ? Colors.green.shade700 : Colors.red.shade700,
                  size: 16,
                ),
            ],
          ),
        );
      },
    );
  }
}

