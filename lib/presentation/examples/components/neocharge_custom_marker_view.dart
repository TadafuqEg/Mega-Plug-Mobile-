import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:megaplug/config/extension/station_status.dart';
import 'package:megaplug/config/res.dart';
import 'package:megaplug/widgets/app_widgets/app_text.dart';

import 'neocharge_marker_bg.dart';

class NeoChargeCustomMarkerView extends StatelessWidget {
  final String? count;
  final StationStatus stationStatus;
  final bool isDc;

  const NeoChargeCustomMarkerView({
    super.key,
    this.count,
    required this.stationStatus,
    this.isDc = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NeoChargeMarkerBgShape(
          width: 70,
          height: 85,
          color: _getNeoChargeColor(stationStatus),
        ),
        Padding(
          padding: const EdgeInsets.all(4.0),
          child: Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    isDc && count == null ? Res.fastChargeIcon : Res.strokeIcon,
                    width: count == null
                        ? isDc && count == null
                            ? 30
                            : 20
                        : 13,
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                  Offstage(
                    offstage: count == null,
                    child: AppText(
                      text: count ?? '',
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Get NeoCharge theme colors based on station status
  Color _getNeoChargeColor(StationStatus status) {
    switch (status) {
      case StationStatus.area:
        return const Color(0xFF07C355); // Brand Primary Color - 02 (Green)
      case StationStatus.available:
        return const Color(0xFF07C355); // Brand Primary Color - 02 (Green)
      case StationStatus.unavailable:
        return const Color(0xFFF44336); // Red for unavailable
      case StationStatus.inUse:
        return const Color(0xFFABDB35); // Brand Primary Color - 04 (Yellow-Green)
    }
  }
}
