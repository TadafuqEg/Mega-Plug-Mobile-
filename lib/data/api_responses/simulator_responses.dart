class SimulatorStationResponse {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;

  SimulatorStationResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory SimulatorStationResponse.fromJson(Map<String, dynamic> json) {
    return SimulatorStationResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'],
    );
  }
}

class SimulatorStationsResponse {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;

  SimulatorStationsResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory SimulatorStationsResponse.fromJson(Map<String, dynamic> json) {
    return SimulatorStationsResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'],
    );
  }
}

class SimulatorSessionResponse {
  final bool success;
  final String message;
  final SimulatorSessionData? data;

  SimulatorSessionResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory SimulatorSessionResponse.fromJson(Map<String, dynamic> json) {
    return SimulatorSessionResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? SimulatorSessionData.fromJson(json['data']) : null,
    );
  }
}

class SimulatorSessionData {
  final String sessionId;
  final Map<String, dynamic>? session;
  final Map<String, dynamic>? simulationOptions;

  SimulatorSessionData({
    required this.sessionId,
    this.session,
    this.simulationOptions,
  });

  factory SimulatorSessionData.fromJson(Map<String, dynamic> json) {
    return SimulatorSessionData(
      sessionId: json['session_id'] ?? '',
      session: json['session'],
      simulationOptions: json['simulation_options'],
    );
  }
}

class SimulatorSessionStatusResponse {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;

  SimulatorSessionStatusResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory SimulatorSessionStatusResponse.fromJson(Map<String, dynamic> json) {
    return SimulatorSessionStatusResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'],
    );
  }
}

class SimulatorStatsResponse {
  final bool success;
  final String message;
  final SimulatorStatsData? data;

  SimulatorStatsResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory SimulatorStatsResponse.fromJson(Map<String, dynamic> json) {
    return SimulatorStatsResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? SimulatorStatsData.fromJson(json['data']) : null,
    );
  }
}

class SimulatorStatsData {
  final int activeSessions;
  final int totalStations;
  final int simulationSpeed;
  final Map<String, String> stationsStatus;

  SimulatorStatsData({
    required this.activeSessions,
    required this.totalStations,
    required this.simulationSpeed,
    required this.stationsStatus,
  });

  factory SimulatorStatsData.fromJson(Map<String, dynamic> json) {
    return SimulatorStatsData(
      activeSessions: json['active_sessions'] ?? 0,
      totalStations: json['total_stations'] ?? 0,
      simulationSpeed: json['simulation_speed'] ?? 1,
      stationsStatus: Map<String, String>.from(json['stations_status'] ?? {}),
    );
  }
}

class SimulatorTestConnectionResponse {
  final bool success;
  final String message;
  final SimulatorConnectionData? data;

  SimulatorTestConnectionResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory SimulatorTestConnectionResponse.fromJson(Map<String, dynamic> json) {
    return SimulatorTestConnectionResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? SimulatorConnectionData.fromJson(json['data']) : null,
    );
  }
}

class SimulatorConnectionData {
  final String simulatorStatus;
  final int activeSessions;
  final int totalStations;
  final int simulationSpeed;
  final String timestamp;

  SimulatorConnectionData({
    required this.simulatorStatus,
    required this.activeSessions,
    required this.totalStations,
    required this.simulationSpeed,
    required this.timestamp,
  });

  factory SimulatorConnectionData.fromJson(Map<String, dynamic> json) {
    return SimulatorConnectionData(
      simulatorStatus: json['simulator_status'] ?? '',
      activeSessions: json['active_sessions'] ?? 0,
      totalStations: json['total_stations'] ?? 0,
      simulationSpeed: json['simulation_speed'] ?? 1,
      timestamp: json['timestamp'] ?? '',
    );
  }
}
