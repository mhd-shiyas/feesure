import 'dart:convert';
import 'dart:io' if (dart.library.io) 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';
import 'package:universal_html/html.dart' as html;

import '../../core/app_export.dart';
import './widgets/offline_indicator_widget.dart';
import './widgets/receipt_content_widget.dart';
import './widgets/receipt_header_widget.dart';
import './widgets/share_options_widget.dart';
import './widgets/verification_status_widget.dart';

class ReceiptViewerScreen extends StatefulWidget {
  const ReceiptViewerScreen({Key? key}) : super(key: key);

  @override
  State<ReceiptViewerScreen> createState() => _ReceiptViewerScreenState();
}

class _ReceiptViewerScreenState extends State<ReceiptViewerScreen> {
  bool _isOffline = false;
  bool _isVerified = true;
  bool _isDownloading = false;
  String? _verificationError;

  // Mock receipt data
  final Map<String, dynamic> _receiptData = {
    "receiptId": "RCP20250913102512",
    "collegeName": "Springfield University",
    "collegeAddress": "123 Education Street, Academic City, AC 12345",
    "studentName": "John Doe",
    "rollNumber": "CS2021001",
    "department": "Computer Science",
    "semester": "6th Semester",
    "academicYear": "2024-2025",
    "feeType": "Semester Fee",
    "amount": "\$2,500.00",
    "paymentMethod": "UPI",
    "paymentDate": "September 13, 2025",
    "dueDate": "September 15, 2025",
    "transactionId": "TXN20250913102512",
    "referenceNumber": "REF789456123",
    "gateway": "Razorpay",
    "generatedDate": "September 13, 2025 10:25 AM",
    "fileSize": "245 KB",
    "verificationCode": "a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6",
  };

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _listenToConnectivity();
  }

  void _checkConnectivity() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    setState(() {
      _isOffline = connectivityResult == ConnectivityResult.none;
    });
  }

  void _listenToConnectivity() {
    Connectivity()
        .onConnectivityChanged
        .listen((ConnectivityResult result) {
      setState(() {
        _isOffline = result == ConnectivityResult.none;
      });
    });
  }

  Future<void> _downloadReceipt() async {
    setState(() {
      _isDownloading = true;
    });

    try {
      // Generate receipt content
      final receiptContent = _generateReceiptContent();
      final fileName = 'receipt_${_receiptData["receiptId"]}.txt';

      if (kIsWeb) {
        // Web download
        final bytes = utf8.encode(receiptContent);
        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute("download", fileName)
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        // Mobile download
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/$fileName');
        await file.writeAsString(receiptContent);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                CustomIconWidget(
                  iconName: 'check_circle',
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Receipt downloaded successfully',
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            backgroundColor: AppTheme.getSuccessColor(true),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                CustomIconWidget(
                  iconName: 'error',
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                const Text('Failed to download receipt'),
              ],
            ),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  String _generateReceiptContent() {
    return '''
PAYMENT RECEIPT
${_receiptData["collegeName"]}
${_receiptData["collegeAddress"]}

Receipt ID: ${_receiptData["receiptId"]}
Generated: ${_receiptData["generatedDate"]}

STUDENT INFORMATION
Name: ${_receiptData["studentName"]}
Roll Number: ${_receiptData["rollNumber"]}
Department: ${_receiptData["department"]}
Semester: ${_receiptData["semester"]}
Academic Year: ${_receiptData["academicYear"]}

PAYMENT DETAILS
Fee Type: ${_receiptData["feeType"]}
Amount: ${_receiptData["amount"]}
Payment Method: ${_receiptData["paymentMethod"]}
Payment Date: ${_receiptData["paymentDate"]}
Due Date: ${_receiptData["dueDate"]}

TRANSACTION INFORMATION
Transaction ID: ${_receiptData["transactionId"]}
Reference Number: ${_receiptData["referenceNumber"]}
Gateway: ${_receiptData["gateway"]}
Status: Payment Successful

VERIFICATION
SHA256 Code: ${_receiptData["verificationCode"]}

This is a digitally generated receipt. No signature required.
''';
  }

  void _shareReceipt() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ShareOptionsWidget(
        onEmailShare: () {
          Navigator.pop(context);
          _shareViaEmail();
        },
        onMessageShare: () {
          Navigator.pop(context);
          _shareViaMessage();
        },
        onCloudShare: () {
          Navigator.pop(context);
          _shareViaCloud();
        },
        onSocialShare: () {
          Navigator.pop(context);
          _shareViaSocial();
        },
      ),
    );
  }

  void _shareViaEmail() async {
    final receiptContent = _generateReceiptContent();
    await Share.share(
      receiptContent,
      subject: 'Payment Receipt - ${_receiptData["receiptId"]}',
    );
  }

  void _shareViaMessage() async {
    final receiptContent = _generateReceiptContent();
    await Share.share(receiptContent);
  }

  void _shareViaCloud() async {
    final receiptContent = _generateReceiptContent();
    await Share.share(receiptContent);
  }

  void _shareViaSocial() async {
    final receiptContent = _generateReceiptContent();
    await Share.share(receiptContent);
  }

  void _verifyQRCode() {
    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              CustomIconWidget(
                iconName: 'wifi_off',
                color: Colors.white,
                size: 20,
              ),
              SizedBox(width: 2.w),
              const Text('QR verification requires internet connection'),
            ],
          ),
          backgroundColor: AppTheme.getWarningColor(true),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
      return;
    }

    Navigator.pushNamed(context, '/qr-scanner-screen').then((result) {
      if (result != null && result is Map<String, dynamic>) {
        setState(() {
          _isVerified = result['isVerified'] as bool? ?? false;
          _verificationError = result['error'] as String?;
        });
      }
    });
  }

  void _retryVerification() {
    setState(() {
      _isVerified = true;
      _verificationError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            ReceiptHeaderWidget(
              receiptId: _receiptData["receiptId"] as String,
              onShare: _shareReceipt,
              onDownload: _isDownloading ? () {} : _downloadReceipt,
            ),
            OfflineIndicatorWidget(isOffline: _isOffline),
            ReceiptContentWidget(
              receiptData: _receiptData,
              onVerifyQR: _verifyQRCode,
            ),
            if (!_isVerified)
              VerificationStatusWidget(
                isVerified: _isVerified,
                errorMessage: _verificationError,
                onRetry: _retryVerification,
              ),
          ],
        ),
      ),
    );
  }
}