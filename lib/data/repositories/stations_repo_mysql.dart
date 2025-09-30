import 'dart:async';
import 'dart:developer';
import 'package:megaplug/config/clients/api/api_client.dart';
import 'package:megaplug/config/clients/api/api_result.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';
import 'package:megaplug/config/res.dart';
import 'package:megaplug/data/api_responses/station_details_response.dart';
import 'package:megaplug/data/api_responses/station_filter_response.dart';
import 'package:megaplug/domain/entities/api/charge_power_model.dart';
import 'package:megaplug/domain/entities/api/connector_type_model.dart';
import 'package:megaplug/domain/entities/api/status_filter_model.dart';
import 'package:megaplug/domain/entities/station_model.dart';

import '../../domain/repositories/stations_repo.dart';
import '../api_responses/station_search_response.dart';
import '../api_responses/stations_filter_result_response.dart';

class StationsRepositoryImpl extends StationsRepository {
  // MySQL-based implementation instead of Firebase Firestore
  
  @override
  Stream<QuerySnapshot<StationModel>> listenToAllStations({
    List<String>? ids,
  }) {
    AppLogger.logWithGetX("""\n🔍 MySQL Repository: listenToAllStations called
                                      \nIds  => ${ids.toString()}
                                      \nAbout to fetch stations from API...
                                   """);

    // Create a stream controller to simulate Firebase behavior
    final StreamController<QuerySnapshot<StationModel>> controller = 
        StreamController<QuerySnapshot<StationModel>>();

    // Fetch stations from MySQL API immediately
    _fetchStationsFromAPI(ids).then((stations) {
      AppLogger.logWithGetX('📥 MySQL Repository: Received ${stations.length} stations from API');
      
      // Convert API response to Firebase-like format
      final docs = stations.map((station) => 
        QueryDocumentSnapshot<StationModel>(
          StationModel.fromJson(station),
          station['id'] as String,
        )
      ).toList();
      
      final snapshot = QuerySnapshot<StationModel>(docs);
      AppLogger.logWithGetX('📤 MySQL Repository: Sending ${docs.length} stations to stream');
      controller.add(snapshot);
      
      // Close the stream after sending data (REST API doesn't need continuous updates)
      controller.close();
    }).catchError((error, stackTrace) {
      AppLogger.logWithGetX('❌ MySQL Repository: Error fetching stations: $error');
      AppLogger.logWithGetX('❌ MySQL Repository: Error stack trace: $stackTrace');
      controller.addError(error);
      controller.close();
    });

    return controller.stream;
  }

  /// Simple method to get stations directly from API (no streams)
  Future<List<StationModel>> getStationsDirectly({List<String>? ids}) async {
    AppLogger.logWithGetX('🚀 MySQL Repository: getStationsDirectly called with ids: $ids');
    
    try {
      final stationsData = await _fetchStationsFromAPI(ids);
      final stations = stationsData.map((station) => StationModel.fromJson(station)).toList();
      
      AppLogger.logWithGetX('✅ MySQL Repository: Successfully converted ${stations.length} stations to StationModel');
      return stations;
    } catch (e) {
      AppLogger.logWithGetX('❌ MySQL Repository: Error in getStationsDirectly: $e');
      rethrow;
    }
  }

      /// Fetch stations from MySQL API
      Future<List<Map<String, dynamic>>> _fetchStationsFromAPI(List<String>? ids) async {
        AppLogger.logWithGetX('🌐 MySQL Repository: _fetchStationsFromAPI called with ids: $ids');
        
        try {
          if (ids == null || ids.isEmpty) {
            // Fetch all stations
            AppLogger.logWithGetX('🌐 MySQL Repository: Fetching ALL stations from API endpoint: ${Res.apiMobileStationsAll}');
            AppLogger.logWithGetX('🌐 MySQL Repository: About to call APIClient.instance.get...');
            
            final result = await APIClient.instance.get<List<dynamic>>(
              endPoint: Res.apiMobileStationsAll,
              fromJson: (json) => json['data'] as List<dynamic>,
            );
            
            AppLogger.logWithGetX('🌐 MySQL Repository: APIClient call completed. Result: ${result.runtimeType}');
            AppLogger.logWithGetX('🌐 MySQL Repository: Result isSuccess: ${result.isSuccess()}');
            
            if (result.isSuccess()) {
              final stations = result.getData().cast<Map<String, dynamic>>();
              AppLogger.logWithGetX('✅ MySQL Repository: Successfully fetched ${stations.length} stations');
              AppLogger.logWithGetX('✅ MySQL Repository: First station: ${stations.isNotEmpty ? stations.first : "No stations"}');
              return stations;
            } else {
              AppLogger.logWithGetX('❌ MySQL Repository: API call failed: ${result.getError()}');
              throw Exception('Failed to fetch stations: ${result.getError()}');
            }
          } else {
            // Fetch specific stations by IDs
            AppLogger.logWithGetX('🌐 MySQL Repository: Fetching specific stations by IDs from API endpoint: ${Res.apiMobileStationsByIds}');
            AppLogger.logWithGetX('🌐 MySQL Repository: About to call APIClient.instance.post...');
            
            final result = await APIClient.instance.post<List<dynamic>>(
              endPoint: Res.apiMobileStationsByIds,
              requestBody: {'ids': ids},
              fromJson: (json) => json['data'] as List<dynamic>,
            );
            
            AppLogger.logWithGetX('🌐 MySQL Repository: APIClient call completed. Result: ${result.runtimeType}');
            AppLogger.logWithGetX('🌐 MySQL Repository: Result isSuccess: ${result.isSuccess()}');
            
            if (result.isSuccess()) {
              final stations = result.getData().cast<Map<String, dynamic>>();
              AppLogger.logWithGetX('✅ MySQL Repository: Successfully fetched ${stations.length} specific stations');
              return stations;
            } else {
              AppLogger.logWithGetX('❌ MySQL Repository: API call failed: ${result.getError()}');
              throw Exception('Failed to fetch stations by IDs: ${result.getError()}');
            }
          }
        } catch (e, stackTrace) {
          AppLogger.logWithGetX('❌ MySQL Repository: Exception in _fetchStationsFromAPI: $e');
          AppLogger.logWithGetX('❌ MySQL Repository: Stack trace: $stackTrace');
          rethrow;
        }
      }

  @override
  Future<ApiResult<StationFilterResponse>> getStationFilter() async {
    return APIClient.instance.get<StationFilterResponse>(
      endPoint: Res.apiGetStationFilter,
      fromJson: StationFilterResponse.fromJson,
    );
  }

  @override
  Future<ApiResult<StationSearchResponse>> searchForStations({
    required String query,
  }) async {
    return APIClient.instance.get<StationSearchResponse>(
      endPoint: "${Res.apiStationSearch}?query=$query",
      fromJson: StationSearchResponse.fromJson,
    );
  }

  @override
  Future<ApiResult<StationsFilterResultResponse>> filterStations({
    List<StatusFilterModel>? statusFilter,
    List<ConnectorTypeModel>? connectorTypesFilter,
    ChargePowerModel? chargePowerFilter,
  }) async {
    AppLogger.logWithGetX('Status Filter ids'
        ' => ${statusFilter?.map((e) => e.key).toList()}');
    AppLogger.logWithGetX('Connector Types Filter ids'
        ' => ${connectorTypesFilter?.map((e) => e.id).toList()}');
    AppLogger.logWithGetX('Charge Power Filter id'
        ' => ${chargePowerFilter?.id}');

    return APIClient.instance.get<StationsFilterResultResponse>(
      endPoint: Res.apiStationFilter,
      fromJson: StationsFilterResultResponse.fromJson,
    );
  }

  @override
  Future<ApiResult<StationDetailsResponse>> getStationById({
    required String stationId,
  }) async {
    return APIClient.instance.get<StationDetailsResponse>(
      endPoint: "${Res.apiStationDetails}/$stationId",
      fromJson: StationDetailsResponse.fromJson,
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> getStationsFromAPI({List<String>? ids}) async {
    try {
      if (ids == null || ids.isEmpty) {
        // Fetch all stations
        return await APIClient.instance.get<Map<String, dynamic>>(
          endPoint: Res.apiMobileStationsAll,
          fromJson: (json) => json as Map<String, dynamic>,
        );
      } else {
        // Fetch specific stations by IDs
        return await APIClient.instance.post<Map<String, dynamic>>(
          endPoint: Res.apiMobileStationsByIds,
          requestBody: {'ids': ids},
          fromJson: (json) => json as Map<String, dynamic>,
        );
      }
    } catch (e) {
      AppLogger.logWithGetX('Error fetching stations from MySQL API: $e');
      return ApiFailure('Failed to fetch stations: $e');
    }
  }
}
