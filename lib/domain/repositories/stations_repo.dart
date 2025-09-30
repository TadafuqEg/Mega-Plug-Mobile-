import 'dart:async';

import 'package:megaplug/config/clients/api/api_result.dart';
import 'package:megaplug/data/api_responses/station_details_response.dart';
import 'package:megaplug/data/api_responses/station_filter_response.dart';
import 'package:megaplug/domain/entities/api/charge_power_model.dart';
import 'package:megaplug/domain/entities/api/connector_type_model.dart';

import '../../data/api_responses/station_search_response.dart';
import '../../data/api_responses/stations_filter_result_response.dart';
import '../entities/api/status_filter_model.dart';
import '../entities/station_model.dart';

// MySQL-specific types to replace Firebase types
class QueryDocumentSnapshot<T> {
  final T data;
  final String id;
  
  QueryDocumentSnapshot(this.data, this.id);
}

class QuerySnapshot<T> {
  final List<QueryDocumentSnapshot<T>> docs;
  
  QuerySnapshot(this.docs);
}

abstract class StationsRepository {
  Stream<QuerySnapshot<StationModel>> listenToAllStations({List<String>? ids});

  Future<ApiResult<Map<String, dynamic>>> getStationsFromAPI({List<String>? ids});

  Future<ApiResult<StationFilterResponse>> getStationFilter();

  Future<ApiResult<StationSearchResponse>> searchForStations({
    required String query,
  });

  Future<ApiResult<StationsFilterResultResponse>> filterStations({
    List<StatusFilterModel>? statusFilter,
    List<ConnectorTypeModel>? connectorTypesFilter,
    ChargePowerModel? chargePowerFilter,
  });

  Future<ApiResult<StationDetailsResponse>> getStationById({
    required String stationId,
  });
}
