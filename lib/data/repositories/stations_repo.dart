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

// Custom implementations to maintain Firebase compatibility
class CustomQueryDocumentSnapshot<T> extends QueryDocumentSnapshot<T> {
  final T _data;
  final String _id;
  
  CustomQueryDocumentSnapshot(this._data, this._id);
  
  @override
  T data() => _data;
  
  @override
  String get id => _id;
  
  @override
  DocumentReference<T> get reference => throw UnimplementedError();
  
  @override
  SnapshotMetadata get metadata => throw UnimplementedError();
  
  @override
  bool get exists => true;
  
  @override
  dynamic operator [](Object field) => throw UnimplementedError();
  
  @override
  dynamic get(Object field) => throw UnimplementedError();
}

class CustomQuerySnapshot<T> extends QuerySnapshot<T> {
  final List<QueryDocumentSnapshot<T>> _docs;
  
  CustomQuerySnapshot(this._docs);
  
  @override
  List<QueryDocumentSnapshot<T>> get docs => _docs;
  
  @override
  List<DocumentChange<T>> get docChanges => throw UnimplementedError();
  
  @override
  SnapshotMetadata get metadata => throw UnimplementedError();
  
  @override
  int get size => _docs.length;
}

class StationsRepositoryImpl extends StationsRepository {
  // MySQL-based implementation instead of Firebase Firestore
  
  @override
  Stream<QuerySnapshot<StationModel>> listenToAllStations({
    List<String>? ids,
  }) {
    AppLogger.logWithGetX("""\nListening to stations with MySQL API:
                                      \nIds  => ${ids.toString()}
                                   """);

    // Create a stream controller to simulate Firebase behavior
    final StreamController<QuerySnapshot<StationModel>> controller = 
        StreamController<QuerySnapshot<StationModel>>();

    // Fetch stations from MySQL API
    _fetchStationsFromAPI(ids).then((stations) {
      AppLogger.logWithGetX('📡 Fetched ${stations.length} stations from API');
      
      // Convert API response to Firebase-like format
      final docs = stations.map((station) {
        try {
          final model = StationModel.fromJson(station);
          AppLogger.logWithGetX('📍 Station ${model.id}: ${model.nameEn} at (${model.latitude}, ${model.longitude})');
          return CustomQueryDocumentSnapshot<StationModel>(
            model,
            station['id'] as String,
          );
        } catch (e) {
          AppLogger.logWithGetX('❌ Error parsing station ${station['id']}: $e');
          return null;
        }
      }).where((doc) => doc != null).cast<CustomQueryDocumentSnapshot<StationModel>>().toList();
      
      AppLogger.logWithGetX('✅ Successfully parsed ${docs.length} stations');
      final snapshot = CustomQuerySnapshot<StationModel>(docs);
      controller.add(snapshot);
    }).catchError((error) {
      AppLogger.logWithGetX('❌ Error fetching stations: $error');
      controller.addError(error);
    });

    return controller.stream;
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

  /// Fetch stations from MySQL API (legacy method for stream compatibility)
  Future<List<Map<String, dynamic>>> _fetchStationsFromAPI(List<String>? ids) async {
    try {
      final result = await getStationsFromAPI(ids: ids);
      
      if (result.isSuccess()) {
        final responseData = result.getData();
        final stationsData = responseData['data'] as List<dynamic>?;
        return stationsData?.cast<Map<String, dynamic>>() ?? [];
      } else {
        throw Exception('Failed to fetch stations: ${result.getError()}');
      }
    } catch (e) {
      AppLogger.logWithGetX('Error fetching stations from MySQL API: $e');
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
      queryParameters: {
        if ((statusFilter?.isNotEmpty ?? false) && statusFilter?.first.key != 'ALL')
          'statuses[]': statusFilter?.map((e) => e.key).toList(),
        if (connectorTypesFilter?.isNotEmpty ?? false)
          'connector_types[]': connectorTypesFilter?.map((e) => e.id).toList(),
        if (chargePowerFilter != null) 'charging_powers[]': [chargePowerFilter.id],
      },
    );
  }

  @override
  Future<ApiResult<StationDetailsResponse>> getStationById({required String stationId}) async {
    AppLogger.logWithGetX('Getting station details for id: $stationId');

    return APIClient.instance.get<StationDetailsResponse>(
      endPoint: "${Res.apiStationDetails}/$stationId/details",
      fromJson: StationDetailsResponse.fromJson,
    );
  }
}
