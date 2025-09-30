class Environment {
  static const AppMode appMode = AppMode.local;

  // Centralized MegaPlug Configuration
  static const String megaplugEnvironment = 'local';
  static const String dataSource = 'mysql'; // mysql, firebase
  static const bool firebaseEnabled = false;
  static const bool mysqlEnabled = true;

  // API URLs
  final String _liveBaseUrl = 'http://138.68.71.240/api/v1/';
  final String _stagingBaseUrl = 'http://138.68.71.240:82/api/v1/';
  final String _developmentBaseUrl = 'https://dev.mega-plug.com/api/v1/';
  final String _localBaseUrl = 'http://192.168.60.37:8000/api/v1/';

  // WebSocket URLs
  final String _liveWebSocketUrl = 'ws://138.68.71.240:8083';
  final String _stagingWebSocketUrl = 'ws://138.68.71.240:8083';
  final String _developmentWebSocketUrl = 'wss://dev.mega-plug.com:8083';
  final String _localWebSocketUrl = 'ws://192.168.60.37:8083';

  url() {
    final url = switch (appMode) {
      AppMode.local => _localBaseUrl,
      AppMode.development => _developmentBaseUrl,
      AppMode.staging => _stagingBaseUrl,
      AppMode.live => _liveBaseUrl,
    };
    print('🌐 Environment URL: $url (AppMode: $appMode)');
    return url;
  }

  webSocketUrl() {
    switch (appMode) {
      case AppMode.local:
        return _localWebSocketUrl;
      case AppMode.development:
        return _developmentWebSocketUrl;
      case AppMode.staging:
        return _stagingWebSocketUrl;
      case AppMode.live:
        return _liveWebSocketUrl;
    }
  }

  // Feature flags
  bool get isFirebaseEnabled => firebaseEnabled;
  bool get isMysqlEnabled => mysqlEnabled;
  String get currentDataSource => dataSource;
  String get currentEnvironment => megaplugEnvironment;
}

enum AppMode {
  local,
  development,
  staging,
  live,
}
