import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/config/extension/space_extension.dart';
import 'package:megaplug/config/theme/color_extension.dart';
import 'package:megaplug/presentation/station_details/components/review_card.dart';
import 'package:megaplug/presentation/station_details/controller/station_details_controller.dart';
import 'package:megaplug/widgets/app_widgets/app_text.dart';

class ReviewsView extends StatelessWidget {
  const ReviewsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StationDetailsController>(
      builder: (stationDetailsController) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 0.0),
          child: Column(
            children: [
              Row(
                children: [
                  AppText(
                    text: 'total_reviews'.tr,
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                  8.pw,
                  AppText(
                    text: '(${stationDetailsController.stationDetailsResponse?.data?.station?.totalReviews?.toString() ?? '0'} ${'review'.tr})',
                    fontSize: 14,
                    color: context.kHintTextColor,
                  ),
                ],
              ),
              20.ph,
              ...(stationDetailsController.stationDetailsResponse?.data?.reviews ?? []).map((review) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: ReviewCard(
                    review: review,
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
