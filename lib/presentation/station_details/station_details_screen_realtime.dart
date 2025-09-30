import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/config/extension/station_status.dart';
import 'package:megaplug/config/theme/color_extension.dart';
import 'package:megaplug/data/repositories/stations_repo_mysql.dart';
import 'package:megaplug/presentation/station_details/controller/station_details_controller.dart';
import 'package:megaplug/presentation/widgets/realtime_widgets.dart';
import 'package:megaplug/presentation/interface_controllers/realtime_controller.dart';
import 'package:megaplug/config/clients/storage/storage_client.dart';

import '../../config/helpers/map_helper.dart';
import '../../data/api_responses/station_details_response.dart';

class StationDetailsScreenWithRealtime extends StatefulWidget {
  final String stationId;

  const StationDetailsScreenWithRealtime({super.key, required this.stationId});

  @override
  State<StationDetailsScreenWithRealtime> createState() => _StationDetailsScreenWithRealtimeState();
}

class _StationDetailsScreenWithRealtimeState extends State<StationDetailsScreenWithRealtime> {
  late StationDetailsController _stationDetailsController;
  RealtimeController? _realtimeController;
  
  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }
  
  void _initializeControllers() {
    _stationDetailsController = StationDetailsController(
      stationId: widget.stationId,
      stationsRepository: Get.find<StationsRepositoryImpl>(),
    );
    
    // Initialize real-time controller if available
    if (Get.isRegistered<RealtimeController>()) {
      _realtimeController = Get.find<RealtimeController>();
      _subscribeToStationUpdates();
    }
  }
  
  void _subscribeToStationUpdates() {
    if (_realtimeController != null) {
      final stationIdInt = int.tryParse(widget.stationId);
      if (stationIdInt != null) {
        _realtimeController!.subscribeToStation(stationIdInt);
      }
    }
  }
  
  @override
  void dispose() {
    // Unsubscribe from station updates when leaving the screen
    if (_realtimeController != null) {
      final stationIdInt = int.tryParse(widget.stationId);
      if (stationIdInt != null) {
        _realtimeController!.unsubscribeFromStation(stationIdInt);
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StationDetailsController>(
      init: _stationDetailsController,
      builder: (stationDetailsController) {
        Station? stationModel = stationDetailsController.stationDetailsResponse?.data?.station;
        
        return stationDetailsController.loading
            ? Center(child: CircularProgressIndicator.adaptive())
            : Scaffold(
                backgroundColor: context.kBackgroundColor,
                extendBodyBehindAppBar: true,
                
                // Real-time status indicator in app bar
                appBar: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  actions: [
                    if (_realtimeController != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 16.0),
                        child: RealtimeStatusIndicator(
                          stationId: int.tryParse(widget.stationId),
                          showConnectionStatus: true,
                        ),
                      ),
                  ],
                ),
                
                body: CustomScrollView(
                  slivers: [
                    // Station header with real-time status
                    SliverToBoxAdapter(
                      child: _buildStationHeader(stationModel),
                    ),
                    
                    // Real-time charging progress (if charging)
                    if (_realtimeController?.isCharging == true)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: RealtimeChargingProgressWidget(),
                        ),
                      ),
                    
                    // Station details content
                    SliverToBoxAdapter(
                      child: _buildStationContent(stationModel),
                    ),
                  ],
                ),
                
                // Enhanced bottom navigation with real-time status
                bottomNavigationBar: _buildBottomNavigationBar(stationModel),
              );
      },
    );
  }
  
  Widget _buildStationHeader(Station? stationModel) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Station name and real-time status
          Row(
            children: [
              Expanded(
                child: Text(
                  StorageClient().isAr() ? (stationModel?.nameAr ?? 'Unknown Station') : (stationModel?.nameEn ?? 'Unknown Station'),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (_realtimeController != null && stationModel != null)
                RealtimeStationStatusWidget(
                  stationId: stationModel.id?.toInt() ?? 0,
                  stationName: StorageClient().isAr() ? (stationModel.nameAr ?? 'Station') : (stationModel.nameEn ?? 'Station'),
                ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Station address
          Text(
            StorageClient().isAr() ? (stationModel?.addressAr ?? 'Address not available') : (stationModel?.addressEn ?? 'Address not available'),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Station status banner with real-time updates
          if (stationModel != null)
            _buildStatusBanner(stationModel),
        ],
      ),
    );
  }
  
  Widget _buildStatusBanner(Station stationModel) {
    // Get real-time status if available
    String status = stationModel.status ?? 'Unknown';
    if (_realtimeController != null) {
      final realtimeStatus = _realtimeController!.getStationStatus(stationModel.id?.toInt() ?? 0);
      if (realtimeStatus != null) {
        status = realtimeStatus;
      }
    }
    
    final statusColor = status.getStatusColor();
    final statusText = status.getStatusText();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.ev_station,
            color: statusColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Station Status',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (_realtimeController?.isConnected == true)
            Icon(
              Icons.sync,
              color: statusColor,
              size: 16,
            ),
        ],
      ),
    );
  }
  
  Widget _buildStationContent(Station? stationModel) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          // Connectors with real-time status
          if (stationModel?.connectors != null)
            _buildConnectorsSection(stationModel!.connectors!),
          
          const SizedBox(height: 20),
          
          // Other station details (amenities, reviews, etc.)
          // ... existing content ...
        ],
      ),
    );
  }
  
  Widget _buildConnectorsSection(List<ApiConnectorModel> connectors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Connectors',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        ...connectors.map((connector) => _buildConnectorCard(connector)),
      ],
    );
  }
  
  Widget _buildConnectorCard(ApiConnectorModel connector) {
    // Get real-time connector status if available
    String status = connector.status ?? 'Unknown';
    if (_realtimeController != null && connector.connectorIds != null && connector.connectorIds!.isNotEmpty) {
      final realtimeStatus = _realtimeController!.getConnectorStatus(connector.connectorIds!.first.toInt());
      if (realtimeStatus != null) {
        status = realtimeStatus;
      }
    }
    
    final statusColor = status.getStatusColor();
    final statusText = status.getStatusText();
    final isAvailable = status == 'Available';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isAvailable ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAvailable ? Colors.green.shade200 : Colors.red.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.power,
            color: statusColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  connector.typeName ?? 'Connector',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 14,
                  ),
                ),
                if (connector.powerDisplay != null)
                  Text(
                    connector.powerDisplay!,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          if (_realtimeController?.isConnected == true)
            Icon(
              Icons.sync,
              color: statusColor,
              size: 16,
            ),
        ],
      ),
    );
  }
  
  Widget _buildBottomNavigationBar(Station? stationModel) {
    return Container(
      margin: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: context.kPrimaryColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (stationModel?.latLng() != null) {
              MapHelper.openMap(
                stationModel!.latLng().latitude,
                stationModel.latLng().longitude,
              );
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.navigation,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Navigate to Station',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                // Real-time connection indicator
                if (_realtimeController?.isConnected == true)
                  Icon(
                    Icons.wifi,
                    color: Colors.white,
                    size: 16,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

