
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/config/theme/color_extension.dart';
import 'controller/stations_controller.dart';
import 'pages/components/stations_appbar.dart';
import 'pages/stations_list/stations_list.dart';
import 'pages/map/map_view.dart';
import 'websocket_test.dart';

class StationsScreen extends StatefulWidget {
  const StationsScreen({super.key});

  @override
  State<StationsScreen> createState() => _StationsScreenState();
}

class _StationsScreenState extends State<StationsScreen>
    with AutomaticKeepAliveClientMixin {
  final stationsController = Get.find<StationsController>();


  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      backgroundColor: context.kBackgroundColor,
      appBar: StationsAppbar(
        height: 100,
      ),
      body: Stack(
        children: [
          GetBuilder<StationsController>(
            id: StationsController.stationsControllerId,
            builder: (_) => IndexedStack(
              index: stationsController.mapView ? 0 : 1,
              children: [
                MapView(),
                StationsList(),
              ],
            ),
          ),
        ],
      ),
      // Debug WebSocket connection button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          WebSocketConnectionTest.showStatusDialog(context);
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.wifi, color: Colors.white),
      ),
    );
  }


  @override
  bool get wantKeepAlive => true;
}
