import 'dart:convert';
import 'dart:io';

import 'package:megaplug/config/clients/api/api_client.dart';
import 'package:megaplug/config/clients/api/api_result.dart';
import 'package:megaplug/config/clients/storage/storage_client.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';
import 'package:megaplug/config/res.dart';
import 'package:megaplug/data/api_responses/edit_profile_response.dart';
import 'package:megaplug/data/api_responses/general_response.dart';
import 'package:megaplug/data/api_responses/mysql_responses.dart';
import 'package:megaplug/data/services/mysql_file_storage_service.dart';
import 'package:megaplug/domain/entities/api/user_model.dart';

import '../../domain/repositories/profile_repo.dart';

class ProfileRepositoryImpl extends ProfileRepository {
  final MysqlFileStorageService _mysqlStorageService = MysqlFileStorageService();

  @override
  Future<ApiResult<GeneralResponse>> logout() async {
    return APIClient.instance.post(
      endPoint: Res.apiLogout,
      fromJson: GeneralResponse.fromJson,
      requestBody: {},
    );
  }

  @override
  ApiResult<UserModel> getUserProfile() {
    String? userString = StorageClient().get(StorageClientKeys.user);

    if (userString == null) {
      return ApiFailure('User not found!');
    }
    UserModel userModel = UserModel.fromJson(
      jsonDecode(userString),
    );
    return ApiSuccess(userModel);
  }

  @override
  Future<ApiResult<GeneralResponse>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    return APIClient.instance.put(
      endPoint: Res.apiChangePassword,
      fromJson: GeneralResponse.fromJson,
      requestBody: {
        "current_password": oldPassword,
        "password": newPassword,
        "password_confirmation": confirmPassword,
      },
    );
  }

  @override
  Future<ApiResult<EditProfileResponse>> editProfile({
    String? name,
    String? email,
    String? phone,
    File? profileImage,
  }) async {
    try {
      // If profile image is provided, upload it using MySQL storage
      String? imageUrl;
      if (profileImage != null) {
        AppLogger.logWithGetX('Uploading profile image to MySQL storage...');
        
        final uploadResult = await _mysqlStorageService.uploadProfileImage(
          imageFile: profileImage,
          userId: getUserProfile().getData().id?.toInt() ?? 0,
        );
        
        if (uploadResult.isSuccess()) {
          imageUrl = uploadResult.getData().data?.url;
          AppLogger.logWithGetX('Profile image uploaded successfully: $imageUrl');
        } else {
          AppLogger.logWithGetX('Failed to upload profile image: ${uploadResult.getError()}');
          return ApiFailure('Failed to upload profile image');
        }
      }

      // Update profile with the new image URL
      return APIClient.instance.post(
        endPoint: Res.apiEditProfile,
        fromJson: EditProfileResponse.fromJson,
        requestBody: {
          "name": name,
          "email": email,
          "phone": phone,
          if (imageUrl != null) "avatar": imageUrl,
        },
      );
    } catch (e) {
      AppLogger.logWithGetX('Error editing profile: $e');
      return ApiFailure('Failed to edit profile: $e');
    }
  }

  @override
  Future<ApiResult<GeneralResponse>> deleteAccount({
    String? reason,
  }) async {
    return APIClient.instance.post(
      endPoint: Res.apiDeleteAccount,
      fromJson: GeneralResponse.fromJson,
      requestBody: reason == null
          ? {}
          : {
              "reason": reason,
            },
    );
  }

  /// Upload file using MySQL storage
  Future<ApiResult<MysqlFileStorageResponse>> uploadFile({
    required File file,
    required String path,
    String category = 'general',
    bool isPublic = true,
  }) async {
    return _mysqlStorageService.uploadFile(
      file: file,
      path: path,
      category: category,
      isPublic: isPublic,
    );
  }

  /// Upload base64 file using MySQL storage
  Future<ApiResult<MysqlFileStorageResponse>> uploadBase64File({
    required String base64String,
    required String path,
    String extension = 'jpg',
    String category = 'general',
    bool isPublic = true,
  }) async {
    return _mysqlStorageService.uploadBase64File(
      base64String: base64String,
      path: path,
      extension: extension,
      category: category,
      isPublic: isPublic,
    );
  }

  /// List files from MySQL storage
  Future<ApiResult<List<FileStorageData>>> listFiles({
    String? path,
    String? category,
    int? userId,
  }) async {
    return _mysqlStorageService.listFiles(
      path: path,
      category: category,
      userId: userId,
    );
  }

  /// Delete file from MySQL storage
  Future<ApiResult<bool>> deleteFile({
    required String pathOrId,
  }) async {
    return _mysqlStorageService.deleteFile(pathOrId: pathOrId);
  }
}
