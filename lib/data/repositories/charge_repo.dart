import 'package:get/instance_manager.dart';
import 'package:megaplug/config/clients/api/api_client.dart';
import 'package:megaplug/config/clients/api/api_result.dart';
import 'package:megaplug/config/res.dart';
import 'package:megaplug/data/api_responses/check_balance_response.dart';
import 'package:megaplug/data/api_responses/general_response.dart';
import 'package:megaplug/data/api_responses/scan_qr_response.dart';
import 'package:megaplug/data/repositories/profile_repo.dart';
import 'package:megaplug/data/services/mysql_charging_session_service.dart';
import 'package:megaplug/data/api_responses/mysql_responses.dart';
import 'package:megaplug/domain/entities/api/user_model.dart';

import '../../config/helpers/logging_helper.dart';
import '../../domain/repositories/charge_repo.dart';

class ChargeRepositoryImpl extends ChargeRepository {
  final MysqlChargingSessionService _mysqlService = MysqlChargingSessionService();

  @override
  Future<ApiResult<ScanQrResponse>> scanQr({required String qrCode}) async {
    return APIClient.instance.get(
      endPoint: '${Res.apiScanQr}?serial=$qrCode',
      fromJson: ScanQrResponse.fromJson,
    );
  }

  @override
  Future<ApiResult<GeneralResponse>> startCharging({
    String? connectorId,
    required String serial,
  }) async {
    ApiResult<UserModel> apiResult = Get.find<ProfileRepositoryImpl>().getUserProfile();
    UserModel userModel = apiResult.getData();

    return APIClient.instance.post(
      endPoint: Res.apiStartCharging,
      fromJson: GeneralResponse.fromJson,
      requestBody: {
        if (connectorId != null) 'connectorId': connectorId,
        'chargePointSerial': serial,
        'rfid': userModel.rfid,
      },
    );
  }

  @override
  Future<String?> getTransactionId({
    required String serial,
    String? connectorId,
  }) async {
    AppLogger.logWithGetX('Getting transaction ID from MySQL: ${DateTime.now().second}');
    
    try {
      ApiResult<UserModel> apiResult = Get.find<ProfileRepositoryImpl>().getUserProfile();
      UserModel userModel = apiResult.getData();

      // Get user's active charging sessions
      final result = await _mysqlService.getUserChargingSessions(userId: userModel.id?.toInt() ?? 0);
      
      if (result.isSuccess()) {
        // Find active session for this serial and connector
        final sessions = result.getData() as List<ChargingSessionData>;
        final activeSession = sessions.firstWhere(
          (session) => 
            session.stationId.toString() == serial && 
            session.connectorId.toString() == (connectorId ?? '1') &&
            session.status == 'charging',
          orElse: () => throw StateError('No active session found'),
        );
        
        return activeSession.sessionId;
      }
      
      return null;
    } catch (e) {
      AppLogger.logWithGetX('Error getting transaction ID: $e');
      return null;
    }
  }

  @override
  Stream<ChargingSessionData> listenToChargeSession({
    required String transactionId,
  }) {
    AppLogger.logWithGetX("""\nListening to charging session with MySQL:
                                      \nId  => $transactionId}
                                   """);

    // Use MySQL service for real-time monitoring
    return _mysqlService.listenToChargingSession(sessionId: transactionId);
  }

  @override
  Future<ApiResult<GeneralResponse>> stopCharging({
    required String? transactionId,
    required String serial,
  }) async {
    return APIClient.instance.post(
      endPoint: Res.apiStopCharging,
      fromJson: GeneralResponse.fromJson,
      requestBody: {
        'transactionId': transactionId,
        'chargePointSerial': serial,
      },
    );
  }

  @override
  Future<ApiResult<GeneralResponse>> addReview({
    required double rating,
    required String comment,
    required String stationId,
  }) async {
    return APIClient.instance.post(
      endPoint: Res.apiAddReview,
      fromJson: GeneralResponse.fromJson,
      requestBody: {
        'rating': rating,
        'review': comment,
        'station_id': stationId,
      },
    );
  }

  @override
  Future<ApiResult<CheckBalanceResponse>> checkBalance() async {
    return APIClient.instance.get(
      endPoint: Res.apiCheckBalance,
      fromJson: CheckBalanceResponse.fromJson,
    );
  }
}
