import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:megaplug/config/clients/api/api_result.dart';
import 'package:megaplug/config/clients/storage/storage_client.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';
import 'package:megaplug/config/helpers/offline_handler.dart';

import '../../environment.dart';
import 'network_helper.dart';

enum DioMethods { get, post, patch, put, delete }

class APIClient {
  static const _requestTimeOut = Duration(seconds: 10);

  late final Dio _client;

  static final instance = APIClient._();

  APIClient._() {
    final baseUrl = Environment().url();
    AppLogger.logWithGetX('🌐 API Client initialized with base URL: $baseUrl');
    
    _client = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        headers: {
          HttpHeaders.acceptHeader: 'application/json',
          HttpHeaders.cacheControlHeader: 'no-Cache',
          HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
          HttpHeaders.authorizationHeader: 'Bearer ${StorageClient().apiToken()}',
          "Accept-Language": StorageClient().getAppLanguage(),
          HttpHeaders.acceptLanguageHeader: StorageClient().getAppLanguage()
        },
        followRedirects: false,
        validateStatus: (status) => status! <= 500,
        connectTimeout: _requestTimeOut,
        receiveTimeout: _requestTimeOut,
      ),
    );
    
    // Add interceptors
    _client.interceptors.addAll(_getInterceptors());
  }

  List<Interceptor> _getInterceptors() {
    List<Interceptor> interceptors = [];
    
    // Add custom logging interceptor for better readability
    if (Environment.appMode == AppMode.local) {
      interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            AppLogger.logWithGetX('🚀 ${options.method.toUpperCase()} ${options.uri}');
            if (options.data != null) {
              AppLogger.logWithGetX('📤 Request Body: ${options.data}');
            }
            handler.next(options);
          },
          onResponse: (response, handler) {
            AppLogger.logWithGetX('✅ ${response.statusCode} ${response.requestOptions.uri}');
            AppLogger.logWithGetX('📥 Response: ${response.data}');
            handler.next(response);
          },
          onError: (error, handler) {
            AppLogger.logWithGetX('❌ ${error.response?.statusCode ?? 'ERROR'} ${error.requestOptions.uri}');
            AppLogger.logWithGetX('💥 Error: ${error.message}');
            if (error.response?.data != null) {
              AppLogger.logWithGetX('📥 Error Response: ${error.response?.data}');
            }
            handler.next(error);
          },
        ),
      );
    }
    
    return interceptors;
  }

  void updateAcceptedLanguageHeader(String language) {
    _client.options.headers[HttpHeaders.acceptLanguageHeader] = language;
  }

  void updateTokenHeader(String? token, {String? tokenType}) {
    if (token == null) {
      _client.options.headers.remove(HttpHeaders.authorizationHeader);
      return;
    }
    _client.options.headers[HttpHeaders.authorizationHeader] = '${tokenType ?? 'Bearer'} $token';
  }

  Future<ApiResult<T>> get<T>({
    required String endPoint,
    required T Function(dynamic) fromJson,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      if (await OfflineHandler.isConnected()) {
        Response response = await _client.get(
          endPoint,
          queryParameters: queryParameters,
        );
        if (NetworkHelper.isSuccess(response)) {
          return ApiSuccess(fromJson(response.data));
        } else {
          return NetworkHelper.handleCommonNetworkCases(response);
        }
      } else {
        return ApiFailure(
          StorageClient().isAr() ? 'لا يوجد اتصال بالإنترنت' : 'Check your internet connection and try again.',
        );
      }
    } on DioException catch (error) {
      return NetworkHelper.handleDioError(error);
    } catch (error) {
      AppLogger.logWithGetX(error.toString());

      return ApiFailure(StorageClient().isAr() ? 'للأسف حدث خطأ' : 'Unexpected Error Happened');
    }
  }

  Future<ApiResult<T>> post<T>({
    required String endPoint,
    required T Function(dynamic) fromJson,
    required Map<String, dynamic> requestBody,
    List<MapEntry<String, File>> files = const [],
    Function(double percentage)? onUploadProgress,
    Function(double percentage)? onDownloadProgress,
    bool forceFormData = false,
  }) async {
    try {
      bool haveFiles = false;
      FormData formData = FormData.fromMap({});
      if (files.isNotEmpty || forceFormData) {
        haveFiles = true;
        formData = FormData.fromMap(requestBody);
        formData.files.addAll(files
            .map(
              (e) => MapEntry(
                e.key,
                MultipartFile.fromFileSync(e.value.path, filename: e.value.path.split("/").last),
              ),
            )
            .toList());
      }
      Response response = await _client.post(
        endPoint,
        data: haveFiles ? formData : requestBody,
        onReceiveProgress: (received, total) {
          int percentage = ((received / total) * 100).floor();

          if (onDownloadProgress != null) {
            onDownloadProgress((received / total));
          }
          AppLogger.logWithGetX('Downloading ....$percentage');
        },
        onSendProgress: (sent, total) {
          int percentage = ((sent / total) * 100).floor();
          if (onUploadProgress != null) {
            onUploadProgress((sent / total));
          }
          AppLogger.logWithGetX('Uploading ....$percentage');
        },
      );
      if (NetworkHelper.isSuccess(response)) {
        return ApiSuccess(fromJson(response.data));
      } else {
        return NetworkHelper.handleCommonNetworkCases(response);
      }
    } on DioException catch (error) {
      return NetworkHelper.handleDioError(error);
    } catch (error) {
      return const ApiFailure('Unexpected Error');
    }
  }

  Future<ApiResult<T>> put<T>({
    required String endPoint,
    required T Function(dynamic) fromJson,
    required Map<String, dynamic> requestBody,
    List<MapEntry<String, File>> files = const [],
    Function(double percentage)? onUploadProgress,
    Function(double percentage)? onDownloadProgress,
    bool forceFormData = false,
  }) async {
    try {
      bool haveFiles = false;
      FormData formData = FormData.fromMap({});
      if (files.isNotEmpty || forceFormData) {
        haveFiles = true;
        formData = FormData.fromMap(requestBody);
        formData.files.addAll(files
            .map(
              (e) => MapEntry(
            e.key,
            MultipartFile.fromFileSync(e.value.path, filename: e.value.path.split("/").last),
          ),
        )
            .toList());
      }
      Response response = await _client.put(
        endPoint,
        data: haveFiles ? formData : requestBody,
        onReceiveProgress: (received, total) {
          int percentage = ((received / total) * 100).floor();

          if (onDownloadProgress != null) {
            onDownloadProgress((received / total));
          }
          AppLogger.logWithGetX('Downloading ....$percentage');
        },
        onSendProgress: (sent, total) {
          int percentage = ((sent / total) * 100).floor();
          if (onUploadProgress != null) {
            onUploadProgress((sent / total));
          }
          AppLogger.logWithGetX('Uploading ....$percentage');
        },
      );
      if (NetworkHelper.isSuccess(response)) {
        return ApiSuccess(fromJson(response.data));
      } else {
        return NetworkHelper.handleCommonNetworkCases(response);
      }
    } on DioException catch (error) {
      return NetworkHelper.handleDioError(error);
    } catch (error) {
      return const ApiFailure('Unexpected Error');
    }
  }


  Future<ApiResult<T>> delete<T>({
    required String endPoint,
    required T Function(dynamic) fromJson,
    required Map<String, dynamic> requestBody,
    List<MapEntry<String, File>> files = const [],
  }) async {
    try {
      if (await OfflineHandler.isConnected()) {
        Response response = await _client.delete(endPoint, data: requestBody);
        if (NetworkHelper.isSuccess(response)) {
          return ApiSuccess(fromJson(response.data));
        } else {
          return NetworkHelper.handleCommonNetworkCases(response);
        }
      } else {
        return ApiFailure(
          StorageClient().isAr() ? 'لا يوجد اتصال بالإنترنت' : 'Check your internet connection and try again.',
        );
      }
    } on DioException catch (error) {
      return NetworkHelper.handleDioError(error);
    } catch (error) {
      AppLogger.logWithGetX(error.toString());

      return ApiFailure(StorageClient().isAr() ? 'للأسف حدث خطأ' : 'Unexpected Error Happened');
    }
  }

  Future<ApiResult<T>> patch<T>({
    required String endPoint,
    required T Function(dynamic) fromJson,
    required Map<String, dynamic> requestBody,
    List<MapEntry<String, File>> files = const [],
  }) async {
    try {
      if (await OfflineHandler.isConnected()) {
        Response response = await _client.patch(endPoint, data: requestBody);
        if (NetworkHelper.isSuccess(response)) {
          return ApiSuccess(fromJson(response.data));
        } else {
          return NetworkHelper.handleCommonNetworkCases(response);
        }
      } else {
        return ApiFailure(
          StorageClient().isAr() ? 'لا يوجد اتصال بالإنترنت' : 'Check your internet connection and try again.',
        );
      }
    } on DioException catch (error) {
      return NetworkHelper.handleDioError(error);
    } catch (error) {
      AppLogger.logWithGetX(error.toString());

      return ApiFailure(StorageClient().isAr() ? 'للأسف حدث خطأ' : 'Unexpected Error Happened');
    }
  }
}
