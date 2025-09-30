// Dependency injection container for domain layer
// This ensures proper separation between presentation and domain layers

import 'package:megaplug/domain/interfaces/presentation_interfaces.dart';
import 'package:megaplug/domain/usecases/presentation_usecases.dart';
import 'package:megaplug/domain/repositories/charge_repo.dart';
import 'package:megaplug/domain/repositories/notifications_repo.dart';
import 'package:megaplug/domain/repositories/profile_repo.dart';
import 'package:megaplug/domain/repositories/stations_repo.dart';
import 'package:megaplug/domain/repositories/wallet_repo.dart';
import 'package:megaplug/data/repositories/stations_repo_mysql.dart';
import 'package:megaplug/data/repositories/wallet_repo.dart';
import 'package:megaplug/data/repositories/charge_repo.dart';
import 'package:megaplug/data/repositories/profile_repo.dart';
import 'package:megaplug/data/repositories/notifications_repo.dart';

/// Domain layer dependency injection container
/// This class provides all the interfaces that presentation layers need
class DomainContainer {
  static DomainContainer? _instance;
  static DomainContainer get instance => _instance ??= DomainContainer._();
  
  DomainContainer._();

  // Repository instances
  late final StationsRepository _stationsRepository;
  late final WalletRepository _walletRepository;
  late final ChargeRepository _chargeRepository;
  late final ProfileRepository _profileRepository;
  late final NotificationsRepository _notificationsRepository;

  // Use case instances
  late final IStationUseCase _stationUseCase;
  late final IWalletUseCase _walletUseCase;
  late final IChargingUseCase _chargingUseCase;
  late final IProfileUseCase _profileUseCase;
  late final INotificationUseCase _notificationUseCase;
  late final IDashboardUseCase _dashboardUseCase;
  late final IUIStateUseCase _uiStateUseCase;
  late final ILocationUseCase _locationUseCase;
  late final IAnalyticsUseCase _analyticsUseCase;

  /// Initialize the domain container with concrete implementations
  void initialize() {
    // Initialize repositories
    _stationsRepository = StationsRepositoryImpl();
    _walletRepository = WalletRepositoryImpl();
    _chargeRepository = ChargeRepositoryImpl();
    _profileRepository = ProfileRepositoryImpl();
    _notificationsRepository = NotificationsRepositoryImpl();

    // Initialize use cases
    _stationUseCase = StationUseCase(_stationsRepository);
    _walletUseCase = WalletUseCase(_walletRepository);
    _chargingUseCase = ChargingUseCase(_chargeRepository);
    _profileUseCase = ProfileUseCase(_profileRepository);
    _notificationUseCase = NotificationUseCase(_notificationsRepository);
    _dashboardUseCase = DashboardUseCase(
      _stationUseCase,
      _walletUseCase,
      _notificationUseCase,
    );
    _uiStateUseCase = UIStateUseCase();
    _locationUseCase = LocationUseCase();
    _analyticsUseCase = AnalyticsUseCase();
  }

  /// Get station use case interface
  IStationUseCase get stationUseCase => _stationUseCase;

  /// Get wallet use case interface
  IWalletUseCase get walletUseCase => _walletUseCase;

  /// Get charging use case interface
  IChargingUseCase get chargingUseCase => _chargingUseCase;

  /// Get profile use case interface
  IProfileUseCase get profileUseCase => _profileUseCase;

  /// Get notification use case interface
  INotificationUseCase get notificationUseCase => _notificationUseCase;

  /// Get dashboard use case interface
  IDashboardUseCase get dashboardUseCase => _dashboardUseCase;

  /// Get UI state use case interface
  IUIStateUseCase get uiStateUseCase => _uiStateUseCase;

  /// Get location use case interface
  ILocationUseCase get locationUseCase => _locationUseCase;

  /// Get analytics use case interface
  IAnalyticsUseCase get analyticsUseCase => _analyticsUseCase;

  /// Get all use cases as a map for easy access
  Map<String, dynamic> getAllUseCases() {
    return {
      'station': _stationUseCase,
      'wallet': _walletUseCase,
      'charging': _chargingUseCase,
      'profile': _profileUseCase,
      'notification': _notificationUseCase,
      'dashboard': _dashboardUseCase,
      'uiState': _uiStateUseCase,
      'location': _locationUseCase,
      'analytics': _analyticsUseCase,
    };
  }

  /// Reset the container (useful for testing)
  void reset() {
    _instance = null;
  }
}

/// Extension to make it easier to access domain use cases
extension DomainAccess on Object {
  /// Get domain container instance
  DomainContainer get domain => DomainContainer.instance;
}
