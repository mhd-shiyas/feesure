import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/manual_input_widget.dart';
import './widgets/scanner_header_widget.dart';
import './widgets/scanner_overlay_widget.dart';
import './widgets/verification_result_widget.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({Key? key}) : super(key: key);

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen>
    with WidgetsBindingObserver {
  MobileScannerController? _scannerController;
  bool _isScanning = true;
  bool _isFlashlightOn = false;
  bool _isFlashlightAvailable = false;
  bool _showVerificationResult = false;
  bool _showManualInput = false;
  bool _isVerifying = false;
  Map<String, dynamic>? _verificationResult;
  String? _verificationError;
  final ImagePicker _imagePicker = ImagePicker();

  // Mock receipt database for verification
  final List<Map<String, dynamic>> _mockReceiptDatabase = [
    {
      "qrData": "RECEIPT_001_HASH_ABC123",
      "studentName": "John Smith",
      "rollNumber": "CS2021001",
      "amount": "\$1,200.00",
      "paymentDate": "2025-01-10",
      "transactionId": "TXN_20250110_001",
      "department": "Computer Science",
      "semester": "Fall 2025",
      "isValid": true,
    },
    {
      "qrData": "RECEIPT_002_HASH_DEF456",
      "studentName": "Sarah Johnson",
      "rollNumber": "EE2021002",
      "amount": "\$1,350.00",
      "paymentDate": "2025-01-09",
      "transactionId": "TXN_20250109_002",
      "department": "Electrical Engineering",
      "semester": "Fall 2025",
      "isValid": true,
    },
    {
      "qrData": "RECEIPT_003_HASH_GHI789",
      "studentName": "Michael Brown",
      "rollNumber": "ME2021003",
      "amount": "\$1,100.00",
      "paymentDate": "2025-01-08",
      "transactionId": "TXN_20250108_003",
      "department": "Mechanical Engineering",
      "semester": "Fall 2025",
      "isValid": true,
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeScanner();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scannerController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_scannerController == null) return;

    switch (state) {
      case AppLifecycleState.resumed:
        _scannerController!.start();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _scannerController!.stop();
        break;
      case AppLifecycleState.hidden:
        break;
    }
  }

  Future<void> _initializeScanner() async {
    try {
      // Request camera permission
      if (!kIsWeb && !await _requestCameraPermission()) {
        _showPermissionDeniedDialog();
        return;
      }

      _scannerController = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        facing: CameraFacing.back,
        torchEnabled: false,
      );

      // Check if flashlight is available after controller initialization
      if (!kIsWeb) {
        try {
          // Check flashlight availability using the torch state from controller
          _isFlashlightAvailable = _scannerController!.value.torchState != TorchState.unavailable;
        } catch (e) {
          // Fallback: assume flashlight is not available if there's an error
          _isFlashlightAvailable = false;
        }
      }

      setState(() {});
    } catch (e) {
      _showErrorDialog('Camera initialization failed. Please try again.');
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true;

    final status = await Permission.camera.request();
    return status.isGranted;
  }

  void _onDetect(BarcodeCapture capture) {
    if (!_isScanning || _isVerifying) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String? code = barcodes.first.rawValue;
      if (code != null && code.isNotEmpty) {
        _handleQrCodeDetected(code);
      }
    }
  }

  void _handleQrCodeDetected(String qrData) {
    if (_isVerifying) return;

    setState(() {
      _isScanning = false;
      _isVerifying = true;
    });

    // Provide haptic feedback
    HapticFeedback.mediumImpact();

    // Simulate network delay for verification
    Future.delayed(const Duration(milliseconds: 1500), () {
      _verifyQrCode(qrData);
    });
  }

  void _verifyQrCode(String qrData) {
    try {
      // Search for the QR code in mock database
      final receipt = _mockReceiptDatabase.firstWhere(
        (receipt) => (receipt['qrData'] as String) == qrData,
        orElse: () => {},
      );

      if (receipt.isNotEmpty && (receipt['isValid'] as bool)) {
        // Valid receipt found
        setState(() {
          _verificationResult = receipt;
          _verificationError = null;
          _showVerificationResult = true;
          _isVerifying = false;
        });
      } else {
        // Invalid or not found
        setState(() {
          _verificationResult = null;
          _verificationError = _getRandomErrorMessage();
          _showVerificationResult = true;
          _isVerifying = false;
        });
      }
    } catch (e) {
      setState(() {
        _verificationResult = null;
        _verificationError = 'Network error occurred during verification.';
        _showVerificationResult = true;
        _isVerifying = false;
      });
    }
  }

  String _getRandomErrorMessage() {
    final errors = [
      'Receipt not found in database',
      'QR code has been tampered with',
      'Receipt has expired or been revoked',
      'Invalid QR code format',
    ];
    return errors[(DateTime.now().millisecondsSinceEpoch % errors.length)];
  }

  void _toggleFlashlight() async {
    if (_scannerController == null || !_isFlashlightAvailable) return;

    try {
      await _scannerController!.toggleTorch();
      setState(() {
        _isFlashlightOn = !_isFlashlightOn;
      });
    } catch (e) {
      // Silently handle flashlight toggle errors
    }
  }

  void _closeScanner() {
    Navigator.of(context).pop();
  }

  void _showManualInputDialog() {
    setState(() {
      _showManualInput = true;
      _isScanning = false;
    });
  }

  void _hideManualInput() {
    setState(() {
      _showManualInput = false;
      _isScanning = true;
    });
  }

  void _handleManualInput(String qrData) {
    _hideManualInput();
    _handleQrCodeDetected(qrData);
  }

  void _closeVerificationResult() {
    setState(() {
      _showVerificationResult = false;
      _verificationResult = null;
      _verificationError = null;
      _isScanning = true;
    });
  }

  void _viewFullReceipt() {
    Navigator.pushNamed(context, '/receipt-viewer-screen');
  }

  void _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );

      if (image != null) {
        // In a real implementation, you would use an image processing library
        // to extract QR code from the image. For now, we'll simulate this.
        _showImageProcessingDialog();
      }
    } catch (e) {
      _showErrorDialog('Failed to access gallery. Please try again.');
    }
  }

  void _showImageProcessingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.lightTheme.colorScheme.primary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Processing image...',
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
    );

    // Simulate processing delay
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.of(context).pop();
      // Simulate finding a QR code in the image
      _handleQrCodeDetected('RECEIPT_001_HASH_ABC123');
    });
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Camera Permission Required',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            content: Text(
              'This app needs camera access to scan QR codes. Please grant camera permission in your device settings.',
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                child: Text(
                  'Cancel',
                  style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  openAppSettings();
                },
                child: Text(
                  'Settings',
                  style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Error',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
            content: Text(
              message,
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  'OK',
                  style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          if (_scannerController != null)
            MobileScanner(controller: _scannerController!, onDetect: _onDetect)
          else
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black,
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.lightTheme.colorScheme.secondary,
                  ),
                ),
              ),
            ),

          // Scanner overlay with frame and instructions
          if (!_showVerificationResult && !_showManualInput)
            ScannerOverlayWidget(
              isScanning: _isScanning && !_isVerifying,
              onManualInput: _showManualInputDialog,
            ),

          // Header with close and flashlight buttons
          if (!_showVerificationResult && !_showManualInput)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ScannerHeaderWidget(
                onClose: _closeScanner,
                onFlashlightToggle: _toggleFlashlight,
                isFlashlightOn: _isFlashlightOn,
                isFlashlightAvailable: _isFlashlightAvailable,
              ),
            ),

          // Gallery import button
          if (!_showVerificationResult && !_showManualInput && !kIsWeb)
            Positioned(
              bottom: 8.h,
              right: 4.w,
              child: GestureDetector(
                onTap: _pickImageFromGallery,
                child: Container(
                  width: 14.w,
                  height: 14.w,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface.withValues(
                      alpha: 0.9,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: CustomIconWidget(
                      iconName: 'photo_library',
                      color: AppTheme.lightTheme.colorScheme.primary,
                      size: 6.w,
                    ),
                  ),
                ),
              ),
            ),

          // Verification loading overlay
          if (_isVerifying)
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black.withValues(alpha: 0.8),
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Verifying receipt...',
                        style: AppTheme.lightTheme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Verification result overlay
          if (_showVerificationResult)
            VerificationResultWidget(
              isValid: _verificationResult != null,
              receiptData: _verificationResult,
              errorMessage: _verificationError,
              onClose: _closeVerificationResult,
              onViewFullReceipt:
                  _verificationResult != null ? _viewFullReceipt : null,
            ),

          // Manual input overlay
          if (_showManualInput)
            ManualInputWidget(
              onSubmit: _handleManualInput,
              onCancel: _hideManualInput,
            ),
        ],
      ),
    );
  }
}