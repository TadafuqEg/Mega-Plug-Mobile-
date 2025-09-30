import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_cluster_manager_2/google_maps_cluster_manager_2.dart' as cluster_manager;
import 'package:widget_to_marker/widget_to_marker.dart';
import 'package:megaplug/presentation/interface_controllers/interface_stations_controller.dart';
import 'package:megaplug/domain/entities/station_model.dart';
import 'package:megaplug/config/extension/station_status.dart';
import 'components/neocharge_custom_marker_view.dart';

/// NeoCharge Stations Screen - Comprehensive map and list functionality
class NeoChargeStationsScreen extends StatefulWidget {
  const NeoChargeStationsScreen({super.key});

  @override
  State<NeoChargeStationsScreen> createState() => _NeoChargeStationsScreenState();
}

class _NeoChargeStationsScreenState extends State<NeoChargeStationsScreen> with AutomaticKeepAliveClientMixin {
  final controller = Get.find<InterfaceStationsController>();
  bool _isMapView = true;
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  LatLng? _myLocation;
  late cluster_manager.ClusterManager<StationModel> _clusterManager;
  
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _clusterManager = _initClusterManager();
    
    // Initialize controller with real-time stream
    controller.initialize();
    _getMyLocation();
    
    // Listen to stations changes to update markers
    ever(controller.filteredStations, (_) {
      print('🔄 Stations list changed, updating markers');
      _updateMarkersOnMap();
    });
  }

  cluster_manager.ClusterManager<StationModel> _initClusterManager() {
    return cluster_manager.ClusterManager(
      [],
      _updateMarkers,
      markerBuilder: _markerBuilder,
    );
  }

  Future<Marker> Function(cluster_manager.Cluster<StationModel>) get _markerBuilder => (cluster) async {
        print('🎯 NeoCharge: Creating marker for cluster at (${cluster.location.latitude}, ${cluster.location.longitude})');
        print('   - Cluster has ${cluster.count} items');
        print('   - Is multiple: ${cluster.isMultiple}');
        
        if (!cluster.isMultiple) {
          final station = cluster.items.first;
          print('   - Station: ${station.id} - ${station.nameEn}');
          print('   - Status: ${station.status}');
          print('   - Has DC: ${station.hasDcConnectors()}');
        }
        
        try {
          final marker = Marker(
            markerId: MarkerId(cluster.getId()),
            position: cluster.location,
            onTap: () {
              if (cluster.isMultiple) {
                _animateToPoint(cluster.location);
              } else {
                _showStationDetails(cluster.items.first);
              }
            },
            icon: await NeoChargeCustomMarkerView(
              key: UniqueKey(),
              stationStatus: cluster.isMultiple ? StationStatus.area : cluster.items.first.getStationStatus(),
              count: cluster.isMultiple ? cluster.count.toString() : null,
              isDc: cluster.items.first.hasDcConnectors(),
            ).toBitmapDescriptor(
              logicalSize: const Size(200, 200),
              imageSize: const Size(400, 500),
            ),
          );
          print('✅ Marker created successfully for cluster ${cluster.getId()}');
          return marker;
        } catch (e) {
          print('❌ Error creating marker: $e');
          // Return a default marker as fallback
          return Marker(
            markerId: MarkerId(cluster.getId()),
            position: cluster.location,
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          );
        }
      };

  Future<void> _getMyLocation() async {
    try {
      await controller.getMyLocation();
      // The location is stored in controller.currentLocation.value
      if (controller.currentLocation.value != null) {
        setState(() {
          _myLocation = LatLng(
            controller.currentLocation.value!['latitude']!,
            controller.currentLocation.value!['longitude']!,
          );
        });
        _updateMarkersOnMap();
      }
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  void _updateMarkers(Set<Marker> markers) {
    setState(() {
      _markers = markers;
    });
  }

  void _updateMarkersOnMap() {
    print('🗺️ NeoCharge: Updating markers with ${controller.filteredStations.length} stations');
    print('🗺️ Map controller ready: ${_mapController != null}');
    print('🗺️ Cluster manager ready: ${_clusterManager != null}');
    
    // Check coordinates for all stations
    int validCount = 0;
    int nullCount = 0;
    
    for (var station in controller.filteredStations) {
      if (station.latitude == null || station.longitude == null) {
        nullCount++;
        print('⚠️ Station ${station.id} (${station.nameEn}) has null coordinates: lat=${station.latitude}, lng=${station.longitude}');
      } else {
        validCount++;
        print('✅ Station ${station.id} (${station.nameEn}) has valid coordinates: lat=${station.latitude}, lng=${station.longitude}');
      }
    }
    
    print('📊 Coordinate Summary: $validCount valid, $nullCount null');
    
    // Filter out stations without valid coordinates
    final validStations = controller.filteredStations.where((station) {
      return station.latitude != null && station.longitude != null;
    }).toList();
    
    print('📍 NeoCharge: ${validStations.length} stations will be displayed on map');
    
    // Only update clusters if we have valid stations and map is ready
    if (validStations.isNotEmpty && _mapController != null) {
      try {
        print('🔄 Setting ${validStations.length} items in cluster manager');
        _clusterManager.setItems(validStations);
        print('🔄 Updating cluster manager map');
        _clusterManager.updateMap();
        print('✅ Cluster manager updated successfully');
      } catch (e) {
        print('⚠️ Error updating clusters: $e');
        // Fallback: update markers directly without clustering
        _updateMarkersDirectly(validStations);
      }
    } else if (validStations.isEmpty) {
      print('⚠️ No valid stations to display on map');
      _markers.clear();
      setState(() {});
    } else {
      print('⚠️ Map controller not ready, retrying in 1 second');
      // Retry after a delay
      Future.delayed(const Duration(seconds: 1), () {
        if (_mapController != null) {
          print('🔄 Retrying marker update');
          _updateMarkersOnMap();
        }
      });
    }
  }

  void _updateMarkersDirectly(List<StationModel> stations) {
    print('🔄 Using direct marker update as fallback');
    final markers = <Marker>{};
    
    for (int i = 0; i < stations.length; i++) {
      final station = stations[i];
      markers.add(
        Marker(
          markerId: MarkerId('station_${station.id}'),
          position: LatLng(station.latitude!, station.longitude!),
          infoWindow: InfoWindow(
            title: station.getName(),
            snippet: station.getAddress(),
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );
    }
    
    setState(() {
      _markers = markers;
    });
  }

  void _onMapCreated(GoogleMapController controller) async {
    _mapController = controller;
    
    try {
      // Wait a bit for the map to be fully initialized
      await Future.delayed(const Duration(milliseconds: 1000));
      
      print('🗺️ Setting cluster manager map ID: ${controller.mapId}');
      await _clusterManager.setMapId(controller.mapId);
      print('✅ Cluster manager initialized successfully');
      
      // Update markers after map is ready
      print('🗺️ Calling _updateMarkersOnMap after map initialization');
      _updateMarkersOnMap();
    } catch (e) {
      print('⚠️ Error setting cluster manager map ID: $e');
      // Fallback: use direct markers without clustering
      print('🗺️ Using fallback marker update');
      _updateMarkersOnMap();
    }
  }

  void _moveToMyLocation() {
    if (_myLocation != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(_myLocation!, 15),
      );
    }
  }

  void _animateToPoint(LatLng latLng) async {
    if (_mapController != null) {
      double oldZoom = await _mapController!.getZoomLevel();
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: latLng,
            zoom: oldZoom + 2,
          ),
        ),
      );
    }
  }

  void _showMapTypeDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF001515),
          title: const Text(
            'Map Type',
            style: TextStyle(color: Color(0xFF07C355)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text(
                  'Normal',
                  style: TextStyle(color: Color(0xFFF2F2F2)),
                ),
                onTap: () {
                  Navigator.pop(context);
                  // Map type change logic can be added here
                },
              ),
              ListTile(
                title: const Text(
                  'Satellite',
                  style: TextStyle(color: Color(0xFFF2F2F2)),
                ),
                onTap: () {
                  Navigator.pop(context);
                  // Map type change logic can be added here
                },
              ),
              ListTile(
                title: const Text(
                  'Terrain',
                  style: TextStyle(color: Color(0xFFF2F2F2)),
                ),
                onTap: () {
                  Navigator.pop(context);
                  // Map type change logic can be added here
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
      appBar: AppBar(
        title: const Text(
          'Charging Stations',
          style: TextStyle(
            color: Color(0xFF07C355), // Brand Primary Color - 02
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _isMapView ? Icons.list : Icons.map,
              color: const Color(0xFF07C355), // Brand Primary Color - 02
            ),
            onPressed: () {
              setState(() {
                _isMapView = !_isMapView;
              });
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.refresh,
              color: Color(0xFF07C355), // Brand Primary Color - 02
            ),
            onPressed: () {
              controller.loadStations();
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF07C355), // Brand Primary Color - 02
            ),
          );
        }

        return Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF001515).withOpacity(0.5), // Brand Primary Color - 03
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF07C355).withOpacity(0.3), // Brand Primary Color - 02
                  ),
                ),
                child: TextField(
                  onChanged: controller.searchStations,
                  style: const TextStyle(color: Color(0xFFF2F2F2)), // Brand Primary Color - 01
                  decoration: InputDecoration(
                    hintText: 'Search stations...',
                    hintStyle: TextStyle(
                      color: const Color(0xFFF2F2F2).withOpacity(0.6), // Brand Primary Color - 01
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: const Color(0xFF07C355), // Brand Primary Color - 02
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ),

            // Filter Chips
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: controller.filterOptions.length,
                itemBuilder: (context, index) {
                  final filter = controller.filterOptions[index];
                  final isSelected = controller.selectedFilter.value == filter;
                  
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        filter,
                        style: TextStyle(
                          color: isSelected ? const Color(0xFF001515) : const Color(0xFF07C355), // Brand Primary Color - 02
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        controller.filterStations(filter);
                      },
                      backgroundColor: const Color(0xFF001515).withOpacity(0.5), // Brand Primary Color - 03
                      selectedColor: const Color(0xFF07C355), // Brand Primary Color - 02
                      checkmarkColor: const Color(0xFF001515), // Brand Primary Color - 03
                      side: BorderSide(
                        color: isSelected 
                            ? const Color(0xFF07C355) // Brand Primary Color - 02
                            : const Color(0xFF07C355).withOpacity(0.3), // Brand Primary Color - 02
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // Map/List Toggle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    '${controller.stations.length} stations found',
                    style: const TextStyle(
                      color: Color(0xFF07C355), // Brand Primary Color - 02
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isMapView = !_isMapView;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _isMapView 
                            ? const Color(0xFF07C355).withOpacity(0.2) // Brand Primary Color - 02
                            : const Color(0xFFABDB35).withOpacity(0.2), // Brand Primary Color - 04
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _isMapView 
                              ? const Color(0xFF07C355) // Brand Primary Color - 02
                              : const Color(0xFFABDB35), // Brand Primary Color - 04
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isMapView ? Icons.map : Icons.list,
                            color: _isMapView 
                                ? const Color(0xFF07C355) // Brand Primary Color - 02
                                : const Color(0xFFABDB35), // Brand Primary Color - 04
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _isMapView ? 'Map View' : 'List View',
                            style: TextStyle(
                              color: _isMapView 
                                  ? const Color(0xFF07C355) // Brand Primary Color - 02
                                  : const Color(0xFFABDB35), // Brand Primary Color - 04
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Map or List View
            Expanded(
              child: _isMapView ? _buildMapView() : _buildListView(),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildMapView() {
    return Stack(
      children: [
        // Google Maps
        GoogleMap(
          onMapCreated: _onMapCreated,
          initialCameraPosition: CameraPosition(
            target: _myLocation ?? const LatLng(30.0444, 31.2357), // Default to Cairo, Egypt
            zoom: 15,
          ),
          markers: _markers,
          mapType: MapType.normal,
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          onTap: (LatLng position) {
            // Handle map tap if needed
          },
        ),
        
        // Map Controls
        Positioned(
          top: 20,
          right: 20,
          child: Column(
            children: [
              _buildMapControlButton(
                icon: Icons.my_location,
                onPressed: _moveToMyLocation,
              ),
              const SizedBox(height: 8),
              _buildMapControlButton(
                icon: Icons.layers,
                onPressed: _showMapTypeDialog,
              ),
            ],
          ),
        ),
        
        // Station count overlay
        Positioned(
          top: 20,
          left: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF001515).withOpacity(0.8),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF07C355).withOpacity(0.3),
              ),
            ),
            child: Text(
              '${controller.filteredStations.length} stations',
              style: const TextStyle(
                color: Color(0xFF07C355),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMapControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF001515).withOpacity(0.8), // Brand Primary Color - 03
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF07C355).withOpacity(0.3), // Brand Primary Color - 02
        ),
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: const Color(0xFF07C355), // Brand Primary Color - 02
        ),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildListView() {
    final stations = controller.stations;
    
    if (stations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.electric_bolt,
              color: const Color(0xFF07C355).withOpacity(0.5), // Brand Primary Color - 02
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text(
              'No Stations Found',
              style: TextStyle(
                color: Color(0xFFF2F2F2), // Brand Primary Color - 01
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search or filters',
              style: TextStyle(
                color: const Color(0xFFF2F2F2).withOpacity(0.8), // Brand Primary Color - 01
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: stations.length,
      itemBuilder: (context, index) {
        final station = stations[index];
        return _buildStationCard(station);
      },
    );
  }

  Widget _buildStationCard(StationModel station) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF001515).withOpacity(0.8), // Brand Primary Color - 03
            const Color(0xFF001515).withOpacity(0.6), // Brand Primary Color - 03
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF07C355).withOpacity(0.3), // Brand Primary Color - 02
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF07C355).withOpacity(0.2), // Brand Primary Color - 02
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.electric_bolt,
                  color: const Color(0xFF07C355), // Brand Primary Color - 02
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.getName(),
                      style: const TextStyle(
                        color: Color(0xFFF2F2F2), // Brand Primary Color - 01
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      station.getAddress(),
                      style: TextStyle(
                        color: const Color(0xFFF2F2F2).withOpacity(0.8), // Brand Primary Color - 01
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor(station.getStationStatus().toString()).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getStatusColor(station.getStationStatus().toString()).withOpacity(0.5),
                  ),
                ),
                child: Text(
                  station.getStationStatus().toString(),
                  style: TextStyle(
                    color: _getStatusColor(station.getStationStatus().toString()),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              _buildInfoChip(
                Icons.electric_bolt,
                '${station.getTotalConnectors()} Connectors',
                const Color(0xFF07C355), // Brand Primary Color - 02
              ),
              const SizedBox(width: 12),
              _buildInfoChip(
                Icons.speed,
                station.getChargingPowerText(),
                const Color(0xFFABDB35), // Brand Primary Color - 04
              ),
              const SizedBox(width: 12),
              _buildInfoChip(
                Icons.location_on,
                'Location',
                const Color(0xFFF2F2F2), // Brand Primary Color - 01
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showStationDetails(station),
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Details'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF07C355).withOpacity(0.2), // Brand Primary Color - 02
                    foregroundColor: const Color(0xFF07C355), // Brand Primary Color - 02
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _navigateToStation(station),
                  icon: const Icon(Icons.navigation),
                  label: const Text('Navigate'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFABDB35).withOpacity(0.2), // Brand Primary Color - 04
                    foregroundColor: const Color(0xFFABDB35), // Brand Primary Color - 04
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color,
            size: 16,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return const Color(0xFF07C355); // Brand Primary Color - 02
      case 'charging':
        return const Color(0xFFABDB35); // Brand Primary Color - 04
      case 'offline':
        return Colors.red;
      default:
        return const Color(0xFFF2F2F2); // Brand Primary Color - 01
    }
  }


  void _showStationDetails(StationModel station) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
        title: Text(
          station.getName(),
          style: const TextStyle(
            color: Color(0xFF07C355), // Brand Primary Color - 02
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Address', station.getAddress()),
            _buildDetailRow('Status', station.getStationStatus().toString()),
            _buildDetailRow('Connectors', '${station.getTotalConnectors()}'),
            _buildDetailRow('Power', station.getChargingPowerText()),
            _buildDetailRow('Location', '${station.latitude?.toStringAsFixed(4)}, ${station.longitude?.toStringAsFixed(4)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(
                color: Color(0xFF07C355), // Brand Primary Color - 02
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToStation(station);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF07C355), // Brand Primary Color - 02
              foregroundColor: const Color(0xFFF2F2F2), // Brand Primary Color - 01
            ),
            child: const Text('Navigate'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(
                color: const Color(0xFFF2F2F2).withOpacity(0.8), // Brand Primary Color - 01
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFFF2F2F2), // Brand Primary Color - 01
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToStation(StationModel station) {
    // Show navigation dialog
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Navigating to ${station.getName()}'),
        backgroundColor: const Color(0xFF07C355), // Brand Primary Color - 02
      ),
    );
  }
}
