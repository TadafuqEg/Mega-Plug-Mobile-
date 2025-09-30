import 'dart:convert';
import 'dart:io';
import 'package:megaplug/config/clients/api/api_client.dart';
import 'package:megaplug/config/clients/api/api_result.dart';
import 'package:megaplug/config/res.dart';
import 'package:megaplug/data/api_responses/mysql_responses.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';

class MysqlFileStorageService {
  /// Upload file to MySQL storage
  Future<ApiResult<MysqlFileStorageResponse>> uploadFile({
    required File file,
    required String path,
    String category = 'general',
    bool isPublic = true,
  }) async {
    try {
      final response = await APIClient.instance.post(
        endPoint: Res.apiMysqlStorageUpload,
        fromJson: (json) => MysqlFileStorageResponse.fromJson(json),
        requestBody: {
          'path': path,
          'category': category,
          'is_public': isPublic,
        },
        files: [
          MapEntry('file', file),
        ],
        forceFormData: true,
      );

      AppLogger.logWithGetX('File uploaded successfully: ${file.path}');
      return response as ApiResult<MysqlFileStorageResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error uploading file: $e');
      return ApiFailure('Failed to upload file: $e');
    }
  }

  /// Upload base64 file to MySQL storage
  Future<ApiResult<MysqlFileStorageResponse>> uploadBase64File({
    required String base64String,
    required String path,
    String extension = 'jpg',
    String category = 'general',
    bool isPublic = true,
  }) async {
    try {
      final response = await APIClient.instance.post(
        endPoint: Res.apiMysqlStorageUploadBase64,
        fromJson: (json) => MysqlFileStorageResponse.fromJson(json),
        requestBody: {
          'base64_string': base64String,
          'path': path,
          'extension': extension,
          'category': category,
          'is_public': isPublic,
        },
      );

      AppLogger.logWithGetX('Base64 file uploaded successfully');
      return response as ApiResult<MysqlFileStorageResponse>;
    } catch (e) {
      AppLogger.logWithGetX('Error uploading base64 file: $e');
      return ApiFailure('Failed to upload base64 file: $e');
    }
  }

  /// List files in MySQL storage
  Future<ApiResult<List<FileStorageData>>> listFiles({
    String? path,
    String? category,
    int? userId,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (path != null) queryParams['path'] = path;
      if (category != null) queryParams['category'] = category;
      if (userId != null) queryParams['user_id'] = userId.toString();

      final queryString = queryParams.isNotEmpty 
          ? '?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')}'
          : '';

      final response = await APIClient.instance.get(
        endPoint: '${Res.apiMysqlStorageList}$queryString',
        fromJson: (json) {
          if (json['success'] == true && json['data'] != null) {
            return (json['data'] as List)
                .map((e) => FileStorageData.fromJson(e))
                .toList();
          }
          return <FileStorageData>[];
        },
      );

      AppLogger.logWithGetX('Files listed successfully');
      return response;
    } catch (e) {
      AppLogger.logWithGetX('Error listing files: $e');
      return ApiFailure('Failed to list files: $e');
    }
  }

  /// Get file information
  Future<ApiResult<FileStorageData>> getFileInfo({
    required String pathOrId,
  }) async {
    try {
      final response = await APIClient.instance.get(
        endPoint: '${Res.apiMysqlStorageFileInfo}?path_or_id=$pathOrId',
        fromJson: (json) {
          if (json['success'] == true && json['data'] != null) {
            return FileStorageData.fromJson(json['data']);
          }
          throw Exception('File not found');
        },
      );

      AppLogger.logWithGetX('File info retrieved: $pathOrId');
      return response;
    } catch (e) {
      AppLogger.logWithGetX('Error getting file info: $e');
      return ApiFailure('Failed to get file info: $e');
    }
  }

  /// Delete file from MySQL storage
  Future<ApiResult<bool>> deleteFile({
    required String pathOrId,
  }) async {
    try {
      final response = await APIClient.instance.delete(
        endPoint: Res.apiMysqlStorageDelete,
        fromJson: (json) {
          return json['success'] == true;
        },
        requestBody: {
          'path_or_id': pathOrId,
        },
      );

      AppLogger.logWithGetX('File deleted successfully: $pathOrId');
      return response;
    } catch (e) {
      AppLogger.logWithGetX('Error deleting file: $e');
      return ApiFailure('Failed to delete file: $e');
    }
  }

  /// Convert image file to base64
  Future<String> fileToBase64(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final base64String = base64Encode(bytes);
      return 'data:image/${file.path.split('.').last};base64,$base64String';
    } catch (e) {
      AppLogger.logWithGetX('Error converting file to base64: $e');
      throw Exception('Failed to convert file to base64');
    }
  }

  /// Upload profile image
  Future<ApiResult<MysqlFileStorageResponse>> uploadProfileImage({
    required File imageFile,
    required int userId,
  }) async {
    return uploadFile(
      file: imageFile,
      path: 'profile-images',
      category: 'profile-images',
      isPublic: true,
    );
  }

  /// Upload station image
  Future<ApiResult<MysqlFileStorageResponse>> uploadStationImage({
    required File imageFile,
    required String stationId,
  }) async {
    return uploadFile(
      file: imageFile,
      path: 'station-images',
      category: 'station-images',
      isPublic: true,
    );
  }

  /// Upload document
  Future<ApiResult<MysqlFileStorageResponse>> uploadDocument({
    required File documentFile,
    required String category,
    required int userId,
  }) async {
    return uploadFile(
      file: documentFile,
      path: 'documents',
      category: category,
      isPublic: false,
    );
  }
}
