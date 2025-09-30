import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

enum StationStatus {
  area,
  available,
  inUse,
  unavailable,
}

extension StationStatusEx on StationStatus {
  Color get color {
    switch (this) {
      case StationStatus.area:
        return Color(0xff3EBF80);
      case StationStatus.available:
        return Color(0xff3EBF80);
      case StationStatus.unavailable:
        return Color(0xffF41F52);
      case StationStatus.inUse:
        return Color(0xffE86F00);
    }
  }

  String get text {
    switch (this) {
      case StationStatus.area:
        return 'area';
      case StationStatus.available:
        return 'available';
      case StationStatus.inUse:
        return 'in_use';
      case StationStatus.unavailable:
        return 'unavailable';
    }
  }
}

/// Extension for String to provide status-related methods
extension StringStatusEx on String {
  Color getStatusColor() {
    switch (toLowerCase()) {
      case 'available':
        return const Color(0xff3EBF80);
      case 'inuse':
      case 'in_use':
        return const Color(0xffE86F00);
      case 'unavailable':
        return const Color(0xffF41F52);
      case 'area':
        return const Color(0xff3EBF80);
      default:
        return Colors.grey;
    }
  }

  String getStatusText() {
    switch (toLowerCase()) {
      case 'available':
        return 'Available';
      case 'inuse':
      case 'in_use':
        return 'In Use';
      case 'unavailable':
        return 'Unavailable';
      case 'area':
        return 'Area';
      default:
        return 'Unknown';
    }
  }
}
