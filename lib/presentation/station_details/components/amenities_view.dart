import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:megaplug/config/extension/space_extension.dart';
import 'package:megaplug/config/theme/color_extension.dart';
import 'package:megaplug/domain/entities/api/amenity_model.dart';
import 'package:megaplug/presentation/station_details/controller/station_details_controller.dart';
import 'package:megaplug/widgets/app_widgets/app_network_image.dart';
import 'package:megaplug/widgets/app_widgets/app_text.dart';

import '../../../data/api_responses/station_details_response.dart';

class AmenitiesView extends StatelessWidget {
  const AmenitiesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 0.0),
      child: GetBuilder<StationDetailsController>(
        builder: (stationDetailsController) {
          Station? stationModel = stationDetailsController.stationDetailsResponse?.data?.station;
          return Wrap(
              runSpacing: 20,
              spacing: 12,
              children: (stationModel?.amenities ?? [])
                  .map(
                    (AmenityModel element) => SizedBox(
                      width: (MediaQuery.of(context).size.width - 64) / 2, // 2 per row with proper spacing
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.network(
                              element.imageUrl ?? '',
                              width: 32,
                              height: 32,
                            ),
                            12.pw,
                            Expanded(
                              child: AppText(
                                text: element.toString(),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                maxLines: 2,
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList());
        },
      ),
    );
  }
}
