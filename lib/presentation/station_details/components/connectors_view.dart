import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:megaplug/config/extension/space_extension.dart';
import 'package:megaplug/presentation/station_details/components/connector_card.dart';
import 'package:megaplug/presentation/station_details/controller/station_details_controller.dart';
import 'package:megaplug/widgets/app_widgets/app_text.dart';

import 'station_on_map.dart';

class ConnectorsView extends StatelessWidget {
  const ConnectorsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StationDetailsController>(builder: (stationDetailsController) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 0.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              text: 'connector_type'.tr,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
            16.ph,
            Wrap(
              alignment: WrapAlignment.start,
              spacing: 12,
              runSpacing: 12,
              children: (stationDetailsController.stationDetailsResponse?.data?.station?.connectors ?? [])
                  .map(
                    (connector) => ConnectorCard(connector: connector),
                  )
                  .toList(),
            ),
            24.ph,
            AppText(
              text: 'location'.tr,
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
            12.ph,
            StationOnMap(),
          ],
        ),
      );
    });
  }
}
