import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:get/route_manager.dart';
import 'package:megaplug/config/constants.dart';
import 'package:megaplug/config/extension/space_extension.dart';
import 'package:megaplug/config/language/en.dart';
import 'package:megaplug/config/theme/color_extension.dart';
import 'package:megaplug/presentation/home/pages/charge/components/popups/charge_bottom_view.dart';
import 'package:megaplug/services/image_buffer_service.dart';
import 'package:mobile_scanner/mobile_scanner.dart' hide ScanWindowOverlay;
import 'package:permission_handler/permission_handler.dart';
import '../../../../../config/helpers/logging_helper.dart';
import '../../../../../widgets/app_dialog_view.dart';
import '../../../../../widgets/app_widgets/app_modal_bottom_sheet.dart';
import '../../../../../widgets/app_widgets/app_text.dart';
import '../controller/charge_controller.dart';
import 'overlay/scan_window_overlay.dart';

class ScannerView extends StatefulWidget {
  const ScannerView({super.key});

  @override
  State<ScannerView> createState() => ScannerViewState();
}

class ScannerViewState extends State<ScannerView> with WidgetsBindingObserver {
  MobileScannerController? cameraController;
  bool _isDialogShowing = false;
  bool _isScannerActive = false;
  bool _isDisposed = false;
  final ImageBufferService _bufferService = ImageBufferService();
  final String _scannerBufferId = 'scanner_${DateTime.now().millisecondsSinceEpoch}';

  @override
  void initState() {
    super.initState();
    AppLogger.logWithGetX('📷 Scanner view initialized');
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  Future<void> dispose() async {
    AppLogger.logWithGetX('📷 Scanner view disposing...');
    _isDisposed = true;
    await _disposeCamera();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _disposeCamera() async {
    if (cameraController != null) {
      AppLogger.logWithGetX('📷 Disposing camera controller');
      await cameraController!.dispose();
      cameraController = null;
      _isScannerActive = false;
      _bufferService.releaseBuffer(_scannerBufferId);
    }
  }

  void _pauseScanner() {
    if (_isScannerActive && cameraController != null && !_isDisposed) {
      AppLogger.logWithGetX('📷 Pausing scanner');
      cameraController!.stop();
      _isScannerActive = false;
    }
  }

  void _resumeScanner() {
    if (!_isScannerActive && cameraController != null && !_isDisposed) {
      AppLogger.logWithGetX('📷 Resuming scanner');
      cameraController!.start();
      _isScannerActive = true;
    }
  }

  bool _shouldHandleResume = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed && _shouldHandleResume) {
      _shouldHandleResume = false;
      bool enabled = await checkCameraPermission();
      if (enabled) {
        setState(() {});
      }
    }
  }

  Future<bool> checkCameraPermission() async {
    var status = await Permission.camera.status;

    AppLogger.logWithGetX(status.name);
    if (status.isGranted) {
      return true;
    } else if (status.isDenied) {
      status = await Permission.camera.request();
      return status.isGranted;
    } else if (status.isPermanentlyDenied) {
      Get.dialog(
        Align(
          alignment: AlignmentDirectional.center,
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: AppDialogView(
              title: 'camera_permission'.tr,
              message: 'camera_permission_message'.tr,
              onActionClicked: () async {
                Get.back(closeOverlays: true);
                _shouldHandleResume = true;
                openAppSettings();
              },
              actionText: 'ok'.tr,
            ),
          ),
        ),
        barrierDismissible: false,
      );
      return false;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: checkCameraPermission(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.data == true) {
            return _scannerView();
          } else {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AppText(
                      text: 'camera_permission_message'.tr,
                      centerText: true,
                      maxLines: 3,
                    ),
                    20.ph,
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.kPrimaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        _shouldHandleResume = true;
                        openAppSettings();
                      },
                      child: AppText(
                        text: 'enable_camera_permission'.tr,
                        color: context.kColorOnPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        } else {
          return Center(
            child: CircularProgressIndicator.adaptive(),
          );
        }
      },
    );
  }

  Widget _scannerView() {
    late final scanWindow = Rect.fromCenter(
      center: MediaQuery.sizeOf(context).center(
        const Offset(0, 0),
      ),
      width: MediaQuery.sizeOf(context).width * 0.8,
      height: MediaQuery.sizeOf(context).width * 0.8,
    );

    // Initialize camera controller with proper configuration
    if (cameraController == null) {
      if (_bufferService.acquireBuffer(_scannerBufferId)) {
        AppLogger.logWithGetX('📷 Initializing camera controller');
        cameraController = MobileScannerController(
          detectionSpeed: DetectionSpeed.normal,
          facing: CameraFacing.back,
          torchEnabled: false,
        );
        _isScannerActive = true;
      } else {
        AppLogger.logWithGetX('📷 Cannot initialize camera - buffer limit reached');
        return const Center(
          child: Text('Camera unavailable - too many active cameras'),
        );
      }
    }

    return MobileScanner(
      scanWindow: scanWindow,
      controller: cameraController!,
      onDetect: (barcodeCapture) async {
        if (!_isDialogShowing && barcodeCapture.barcodes.isNotEmpty && !_isDisposed) {
          final barcode = barcodeCapture.barcodes.first;
          final String? code = barcode.rawValue;
          
          AppLogger.logWithGetX('📷 QR Code detected: $code');
          
          if (code != null) {
            _isDialogShowing = true;
            _pauseScanner(); // Properly pause scanner to free buffers

            // Start station loading
            ChargeController.to.scanQr(code);

            // Show bottom sheet
            await showAppModalBottomSheet(
              context: context,
              child: ChargeBottomSheet(serial: code),
            ).then((value) {
              // Resume scanner after dialog closes
              if (!_isDisposed) {
                _resumeScanner();
              }
            });

            _isDialogShowing = false;
          }
        }
      },
      onDetectError: (object, stack) {
        AppLogger.logWithGetX('📷 Scanner error: $object');
        // Restart scanner on error to prevent buffer issues
        if (!_isDisposed) {
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted && !_isDisposed) {
              _resumeScanner();
            }
          });
        }
      },
      placeholderBuilder: (context) => const Center(
        child: CircularProgressIndicator.adaptive(),
      ),
      overlayBuilder: (context, view) {
        return ScanWindowOverlay(
          scanWindow: scanWindow,
          controller: cameraController!,
          borderColor: Colors.white,
          borderRadius: BorderRadius.circular(kRadius),
        );
      },
    );
  }
}
