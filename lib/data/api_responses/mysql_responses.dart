/// Helper function to safely parse double values from API response
double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) {
    try {
      return double.parse(value);
    } catch (e) {
      return null;
    }
  }
  return null;
}

class MysqlChargingSessionResponse {
  final bool success;
  final String message;
  final ChargingSessionData? data;

  MysqlChargingSessionResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory MysqlChargingSessionResponse.fromJson(Map<String, dynamic> json) {
    return MysqlChargingSessionResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? ChargingSessionData.fromJson(json['data']) : null,
    );
  }
}

class ChargingSessionData {
  final String sessionId;
  final int userId;
  final int stationId;
  final int connectorId;
  final String status;
  final double? energyConsumed;
  final double? cost;
  final int? duration;
  final String? startedAt;
  final String? completedAt;
  final String? createdAt;
  final String? updatedAt;

  ChargingSessionData({
    required this.sessionId,
    required this.userId,
    required this.stationId,
    required this.connectorId,
    required this.status,
    this.energyConsumed,
    this.cost,
    this.duration,
    this.startedAt,
    this.completedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory ChargingSessionData.fromJson(Map<String, dynamic> json) {
    return ChargingSessionData(
      sessionId: json['session_id'] ?? '',
      userId: json['user_id'] ?? 0,
      stationId: json['station_id'] ?? 0,
      connectorId: json['connector_id'] ?? 0,
      status: json['status'] ?? '',
      energyConsumed: _parseDouble(json['energy_consumed']),
      cost: _parseDouble(json['cost']),
      duration: json['duration'],
      startedAt: json['started_at'],
      completedAt: json['completed_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

class MysqlStationStatusResponse {
  final bool success;
  final String message;
  final StationStatusData? data;

  MysqlStationStatusResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory MysqlStationStatusResponse.fromJson(Map<String, dynamic> json) {
    return MysqlStationStatusResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? StationStatusData.fromJson(json['data']) : null,
    );
  }
}

class StationStatusData {
  final String stationId;
  final String status;
  final List<ConnectorStatus> connectors;
  final String? lastUpdated;

  StationStatusData({
    required this.stationId,
    required this.status,
    required this.connectors,
    this.lastUpdated,
  });

  factory StationStatusData.fromJson(Map<String, dynamic> json) {
    return StationStatusData(
      stationId: json['station_id'] ?? '',
      status: json['status'] ?? '',
      connectors: (json['connectors'] as List<dynamic>?)
          ?.map((e) => ConnectorStatus.fromJson(e))
          .toList() ?? [],
      lastUpdated: json['last_updated'],
    );
  }
}

class ConnectorStatus {
  final int id;
  final String status;
  final int? power;

  ConnectorStatus({
    required this.id,
    required this.status,
    this.power,
  });

  factory ConnectorStatus.fromJson(Map<String, dynamic> json) {
    return ConnectorStatus(
      id: json['id'] ?? 0,
      status: json['status'] ?? '',
      power: json['power'],
    );
  }
}

class MysqlUserLocationResponse {
  final bool success;
  final String message;
  final UserLocationData? data;

  MysqlUserLocationResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory MysqlUserLocationResponse.fromJson(Map<String, dynamic> json) {
    return MysqlUserLocationResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? UserLocationData.fromJson(json['data']) : null,
    );
  }
}

class UserLocationData {
  final String userId;
  final double latitude;
  final double longitude;
  final double? accuracy;
  final String timestamp;

  UserLocationData({
    required this.userId,
    required this.latitude,
    required this.longitude,
    this.accuracy,
    required this.timestamp,
  });

  factory UserLocationData.fromJson(Map<String, dynamic> json) {
    return UserLocationData(
      userId: json['user_id'] ?? '',
      latitude: _parseDouble(json['latitude']) ?? 0.0,
      longitude: _parseDouble(json['longitude']) ?? 0.0,
      accuracy: _parseDouble(json['accuracy']),
      timestamp: json['timestamp'] ?? '',
    );
  }
}

class MysqlFileStorageResponse {
  final bool success;
  final String message;
  final FileStorageData? data;

  MysqlFileStorageResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory MysqlFileStorageResponse.fromJson(Map<String, dynamic> json) {
    return MysqlFileStorageResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? FileStorageData.fromJson(json['data']) : null,
    );
  }
}

class FileStorageData {
  final String url;
  final String path;
  final String filename;
  final int size;
  final String category;
  final bool isPublic;

  FileStorageData({
    required this.url,
    required this.path,
    required this.filename,
    required this.size,
    required this.category,
    required this.isPublic,
  });

  factory FileStorageData.fromJson(Map<String, dynamic> json) {
    return FileStorageData(
      url: json['url'] ?? '',
      path: json['path'] ?? '',
      filename: json['filename'] ?? '',
      size: json['size'] ?? 0,
      category: json['category'] ?? '',
      isPublic: json['is_public'] ?? true,
    );
  }
}

class MysqlTestConnectionResponse {
  final bool success;
  final String message;
  final TestConnectionData? data;

  MysqlTestConnectionResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory MysqlTestConnectionResponse.fromJson(Map<String, dynamic> json) {
    return MysqlTestConnectionResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? TestConnectionData.fromJson(json['data']) : null,
    );
  }
}

class TestConnectionData {
  final String mysqlRealtimeDatabase;
  final String mysqlStorage;
  final String cloudMessaging;
  final String testSessionId;
  final int storageFilesCount;

  TestConnectionData({
    required this.mysqlRealtimeDatabase,
    required this.mysqlStorage,
    required this.cloudMessaging,
    required this.testSessionId,
    required this.storageFilesCount,
  });

  factory TestConnectionData.fromJson(Map<String, dynamic> json) {
    return TestConnectionData(
      mysqlRealtimeDatabase: json['mysql_realtime_database'] ?? '',
      mysqlStorage: json['mysql_storage'] ?? '',
      cloudMessaging: json['cloud_messaging'] ?? '',
      testSessionId: json['test_session_id'] ?? '',
      storageFilesCount: json['storage_files_count'] ?? 0,
    );
  }
}
