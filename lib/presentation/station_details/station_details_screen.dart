import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:megaplug/config/extension/space_extension.dart';
import 'package:megaplug/config/extension/station_status.dart';
import 'package:megaplug/config/res.dart';
import 'package:megaplug/config/theme/color_extension.dart';
import 'package:megaplug/data/repositories/stations_repo_mysql.dart';
import 'package:megaplug/presentation/home/pages/stations/controller/stations_controller.dart';
import 'package:megaplug/presentation/station_details/components/banners.dart';
import 'package:megaplug/presentation/station_details/components/page_tab.dart';
import 'package:megaplug/presentation/station_details/controller/station_details_controller.dart';
import 'package:megaplug/widgets/app_widgets/app_text.dart';

import '../../config/helpers/map_helper.dart';
import '../../data/api_responses/station_details_response.dart';

class StationDetailsScreen extends StatelessWidget {
  final String stationId;

  const StationDetailsScreen({super.key, required this.stationId});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StationDetailsController>(
      init: StationDetailsController(
        stationId: stationId,
        stationsRepository: Get.find<StationsRepositoryImpl>(),
      ),
      builder: (stationDetailsController) {
        Station? stationModel = stationDetailsController.stationDetailsResponse?.data?.station;
        return stationDetailsController.loading
            ? Center(child: CircularProgressIndicator.adaptive())
            : Scaffold(
                backgroundColor: context.kBackgroundColor,
                extendBodyBehindAppBar: true,
                bottomNavigationBar: GestureDetector(
                  onTap: () {
                    if (stationModel?.latLng() != null) {
                      MapHelper.openMap(
                        stationModel!.latLng().latitude,
                        stationModel.latLng().longitude,
                      );
                    }
                  },
                  child: Container(
                    margin: EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: context.kPrimaryColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            Res.directionsIcon,
                            width: 20,
                            height: 20,
                          ),
                          12.pw,
                          Flexible(
                            child: AppText(
                              text: 'get_directions'.tr,
                              color: context.kColorOnPrimary,
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      StationBanners(
                        sliders: stationModel?.images ?? [],
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(18.0),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: stationModel?.getStationStatus().color,
                                    borderRadius: BorderRadiusDirectional.only(
                                      topEnd: Radius.circular(12),
                                      bottomStart: Radius.circular(12),
                                    ),
                                  ),
                                  child: AppText(
                                    text: stationModel?.getStationStatus().text.tr ?? '',
                                    color: context.kColorOnPrimary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              16.ph,
                              Row(
                                children: [
                                  AppText(
                                    text: stationModel?.toString() ?? '',
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  Spacer(),
                                  SvgPicture.asset(
                                    Res.starIcon,
                                  ),
                                  5.pw,
                                  AppText(
                                    text: stationModel?.averageRating?.toString() ?? '',
                                    fontWeight: FontWeight.w500,
                                  )
                                ],
                              ),
                              12.ph,
                              Row(
                                children: [
                                  SvgPicture.asset(Res.locationIcon),
                                  8.pw,
                                  Expanded(
                                    child: AppText(
                                      text: stationModel?.address() ?? '',
                                      maxLines: 3,
                                    ),
                                  )
                                ],
                              ),
                              16.ph,
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Color(0xffF5F5F5),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AppText(
                                          text: (stationModel?.todayWorkingHours?.isActive ?? false)
                                              ? 'open'.tr
                                              : 'close'.tr,
                                        ),
                                        12.pw,
                                        Container(
                                          width: 7,
                                          height: 7,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: (stationModel?.todayWorkingHours?.isActive ?? false)
                                                ? context.kPrimaryColor
                                                : context.kErrorColor,
                                          ),
                                        ),
                                        12.pw,
                                        AppText(
                                            text:
                                                '${stationModel?.todayWorkingHours?.startTime ?? ''} - ${stationModel?.todayWorkingHours?.endTime ?? ''}')
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              20.ph,
                              Container(
                                decoration: BoxDecoration(
                                  color: Color(0xffFAFAFA),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: PageTab(
                                          index: 0,
                                          title: 'details',
                                        ),
                                      ),
                                      20.pw,
                                      Expanded(
                                        child: PageTab(
                                          index: 1,
                                          title: 'amenities',
                                        ),
                                      ),
                                      20.pw,
                                      Expanded(
                                        child: PageTab(
                                          index: 2,
                                          title: 'reviews',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              16.ph,
                              stationDetailsController.pages[stationDetailsController.pageIndex],
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              );
      },
    );
  }
}
