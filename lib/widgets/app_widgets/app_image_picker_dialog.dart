import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:megaplug/config/clients/storage/storage_client.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';
import 'package:megaplug/config/theme/color_extension.dart';
import 'package:image_picker/image_picker.dart';

import 'app_text.dart';

showAppImageDialog({
  required BuildContext context,
  required Function(File image) onFilePicked,
}) {
  showCupertinoModalPopup(
    context: context,
    builder: (BuildContext context) => _ImagePickerDialog(
      onFilePicked: onFilePicked,
    ),
  );
}

class _ImagePickerDialog extends StatefulWidget {
  final Function(File image) onFilePicked;

  const _ImagePickerDialog({
    required this.onFilePicked,
  });

  @override
  State<_ImagePickerDialog> createState() => _ImagePickerDialogState();
}

class _ImagePickerDialogState extends State<_ImagePickerDialog> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isProcessing = false;

  @override
  void dispose() {
    // Ensure any pending operations are cancelled
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isAr = StorageClient().isAr();
    return CupertinoTheme(
      data: CupertinoThemeData(
        brightness: StorageClient().isDarkMode()
            ? Brightness.dark
            : Brightness.light,
        scaffoldBackgroundColor: context.kBackgroundColor,
      ),
      child: CupertinoActionSheet(
        cancelButton: CupertinoButton(
          onPressed: () => Navigator.pop(context),
          color: context.kBackgroundColor,
          child: AppText(
            text: isAr ? 'إغلاق' : 'Close',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          CupertinoButton(
            color: context.kBackgroundColor,
            child: Row(
              children: <Widget>[
                Icon(
                  CupertinoIcons.photo_camera_solid,
                  color: context.kPrimaryColor,
                ),
                const SizedBox(width: 20),
                AppText(
                  text: isAr ? 'الكاميرا' : 'Camera',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
            onPressed: () async {
              Navigator.pop(context);
              File? imageFile = await _pickImage(gallery: false);
              if (imageFile != null) {
                widget.onFilePicked(imageFile);
              }
            },
          ),
          CupertinoButton(
            color: context.kBackgroundColor,
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.insert_photo,
                  color: context.kPrimaryColor,
                ),
                const SizedBox(width: 20),
                AppText(
                  text: isAr ? 'الاستوديو' : 'Gallery',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
            onPressed: () async {
              try {
                Navigator.pop(context);
                File? imageFile = await _pickImage();
                if (imageFile != null) {
                  widget.onFilePicked(imageFile);
                }
              } catch (e) {
                AppLogger.log(e.toString());
              }
            },
          ),
        ],
      ),
    );
  }

  Future<File?> _pickImage({bool gallery = true}) async {
    if (_isProcessing) {
      AppLogger.logWithGetX('📷 Image picker already processing, ignoring request');
      return null;
    }

    _isProcessing = true;
    AppLogger.logWithGetX('📷 Starting image picker: ${gallery ? 'Gallery' : 'Camera'}');
    
    try {
      XFile? media;
      if (gallery) {
        media = await _imagePicker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1920,
          maxHeight: 1080,
          imageQuality: 85,
        );
      } else {
        media = await _imagePicker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1920,
          maxHeight: 1080,
          imageQuality: 85,
        );
      }

      if (media != null) {
        final file = File(media.path);
        // Verify file exists and is readable
        if (await file.exists()) {
          AppLogger.logWithGetX('📷 Image selected successfully: ${file.path}');
          return file;
        } else {
          AppLogger.logWithGetX('📷 Selected image file does not exist');
          return null;
        }
      }
      
      AppLogger.logWithGetX('📷 No image selected');
      return null;
    } catch (e) {
      AppLogger.logWithGetX('📷 Error picking image: $e');
      return null;
    } finally {
      _isProcessing = false;
    }
  }
}
