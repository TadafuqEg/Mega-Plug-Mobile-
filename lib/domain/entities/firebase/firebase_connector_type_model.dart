class FirebaseConnectorTypeModel {
  final String? chargingPointId;
  final String? status;
  final String? connectorType;
  final String? id;
  final int? connectorTypeId;
  final int? connectorId;
  final String? lastStatusUpdate;
  final String? chargePower;
  final bool? isActive;
  final bool? isDc;

  FirebaseConnectorTypeModel({
    this.chargingPointId,
    this.status,
    this.connectorType,
    this.id,
    this.connectorTypeId,
    this.connectorId,
    this.lastStatusUpdate,
    this.chargePower,
    this.isActive,
    this.isDc,
  });

  factory FirebaseConnectorTypeModel.fromJson(dynamic json) {
    return FirebaseConnectorTypeModel(
      chargingPointId: json['charging_point_id']?.toString(),
      status: json['status']?.toString(),
      connectorType: json['connector_type']?.toString(),
      id: json['id']?.toString(),
      connectorTypeId: json['connector_type_id'] is int 
          ? json['connector_type_id'] as int?
          : int.tryParse(json['connector_type_id']?.toString() ?? ''),
      connectorId: json['connector_id'] is int 
          ? json['connector_id'] as int?
          : int.tryParse(json['connector_id']?.toString() ?? ''),
      lastStatusUpdate: json['last_status_update']?.toString(),
      chargePower: json['charge_power']?.toString(),
      isActive: json['is_active'] is bool 
          ? json['is_active'] as bool?
          : json['is_active']?.toString().toLowerCase() == 'true',
      isDc: json['is_dc'] is bool 
          ? json['is_dc'] as bool?
          : json['is_dc']?.toString().toLowerCase() == 'true',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'charging_point_id': chargingPointId,
      'status': status,
      'connector_type': connectorType,
      'id': id,
      'connector_type_id': connectorTypeId,
      'connector_id': connectorId,
      'last_status_update': lastStatusUpdate,
      'charge_power': chargePower,
      'is_active': isActive,
      'is_dc': isDc,
    };
  }
}
