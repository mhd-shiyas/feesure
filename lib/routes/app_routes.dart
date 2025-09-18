import 'package:flutter/material.dart';
import '../presentation/receipt_viewer_screen/receipt_viewer_screen.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/qr_scanner_screen/qr_scanner_screen.dart';
import '../presentation/fee_payment_screen/fee_payment_screen.dart';
import '../presentation/student_dashboard/student_dashboard.dart';
import '../presentation/student_registration_screen/student_registration_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/splash';
  static const String receiptViewer = '/receipt-viewer-screen';
  static const String login = '/login-screen';
  static const String qrScanner = '/qr-scanner-screen';
  static const String feePayment = '/fee-payment-screen';
  static const String studentDashboard = '/student-dashboard';
  static const String studentRegistration = '/student-registration-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const LoginScreen(),
    receiptViewer: (context) => const ReceiptViewerScreen(),
    login: (context) => const LoginScreen(),
    qrScanner: (context) => const QrScannerScreen(),
    feePayment: (context) => const FeePaymentScreen(),
    studentDashboard: (context) => const StudentDashboard(),
    studentRegistration: (context) => const StudentRegistrationScreen(),
    // TODO: Add your other routes here
  };
}
