import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/greeting_header_widget.dart';
import './widgets/outstanding_fees_alert_widget.dart';
import './widgets/pay_fees_card_widget.dart';
import './widgets/quick_actions_widget.dart';
import './widgets/recent_payments_widget.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({Key? key}) : super(key: key);

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isRefreshing = false;

  // Mock student data
  final Map<String, dynamic> studentData = {
    "id": "STU001",
    "name": "Sarah Johnson",
    "rollNumber": "CS2021001",
    "department": "Computer Science",
    "semester": "7",
    "email": "sarah.johnson@college.edu",
    "outstandingAmount": 2850.00,
    "dueDate": DateTime.now().add(const Duration(days: 15)),
    "hasOverdueFees": false,
    "overdueDays": 0,
    "notificationCount": 3,
  };

  final List<Map<String, dynamic>> recentPayments = [
    {
      "id": "PAY001",
      "amount": 1500.00,
      "description": "Semester 6 Tuition Fee",
      "status": "completed",
      "date": DateTime.now().subtract(const Duration(days: 30)),
      "transactionId": "TXN123456789",
      "receiptUrl": "https://example.com/receipt1.pdf",
    },
    {
      "id": "PAY002",
      "amount": 750.00,
      "description": "Library Fee & Lab Fee",
      "status": "completed",
      "date": DateTime.now().subtract(const Duration(days: 45)),
      "transactionId": "TXN987654321",
      "receiptUrl": "https://example.com/receipt2.pdf",
    },
    {
      "id": "PAY003",
      "amount": 500.00,
      "description": "Sports & Activity Fee",
      "status": "pending",
      "date": DateTime.now().subtract(const Duration(days: 60)),
      "transactionId": "TXN456789123",
      "receiptUrl": "https://example.com/receipt3.pdf",
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _checkOverdueFees();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _checkOverdueFees() {
    final dueDate = studentData["dueDate"] as DateTime;
    final now = DateTime.now();
    final difference = dueDate.difference(now).inDays;

    if (difference < 0) {
      setState(() {
        studentData["hasOverdueFees"] = true;
        studentData["overdueDays"] = difference.abs();
      });
    }
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _isRefreshing = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isRefreshing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Payment status updated'),
          backgroundColor: AppTheme.getSuccessColor(true),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleNotificationTap() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opening notifications...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handlePayNowTap() {
    Navigator.pushNamed(context, '/fee-payment-screen');
  }

  void _handlePaymentTap(Map<String, dynamic> payment) {
    Navigator.pushNamed(
      context,
      '/receipt-viewer-screen',
      arguments: payment,
    );
  }

  void _handleScanReceiptTap() {
    Navigator.pushNamed(context, '/qr-scanner-screen');
  }

  void _handleDownloadAllTap() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Downloading all receipts...'),
        backgroundColor: AppTheme.getSuccessColor(true),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handlePaymentHistoryTap() {
    Navigator.pushNamed(context, '/payment-history-screen');
  }

  void _handleTabChange(int index) {
    switch (index) {
      case 0:
        // Dashboard - already here
        break;
      case 1:
        Navigator.pushNamed(context, '/payment-history-screen');
        break;
      case 2:
        Navigator.pushNamed(context, '/student-profile-screen');
        break;
    }
  }

  Widget _buildDashboardContent() {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: AppTheme.lightTheme.colorScheme.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GreetingHeaderWidget(
              studentName: studentData["name"] as String,
              semester: studentData["semester"] as String,
              notificationCount: studentData["notificationCount"] as int,
              onNotificationTap: _handleNotificationTap,
            ),

            OutstandingFeesAlertWidget(
              hasOverdueFees: studentData["hasOverdueFees"] as bool,
              overdueDays: studentData["overdueDays"] as int,
              onPayNowTap: _handlePayNowTap,
            ),

            PayFeesCardWidget(
              outstandingAmount: studentData["outstandingAmount"] as double,
              dueDate: studentData["dueDate"] as DateTime,
              onPayNowTap: _handlePayNowTap,
            ),

            SizedBox(height: 2.h),

            RecentPaymentsWidget(
              recentPayments: recentPayments,
              onPaymentTap: _handlePaymentTap,
            ),

            SizedBox(height: 2.h),

            QuickActionsWidget(
              onScanReceiptTap: _handleScanReceiptTap,
              onDownloadAllTap: _handleDownloadAllTap,
              onPaymentHistoryTap: _handlePaymentHistoryTap,
            ),

            SizedBox(height: 10.h), // Bottom padding for FAB
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: _isRefreshing
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Syncing payment status...',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            : _buildDashboardContent(),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: AppTheme.lightTheme.colorScheme.shadow,
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: TabBar(
          controller: _tabController,
          onTap: _handleTabChange,
          tabs: [
            Tab(
              icon: CustomIconWidget(
                iconName: 'dashboard',
                color: _tabController.index == 0
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 6.w,
              ),
              text: 'Dashboard',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'history',
                color: _tabController.index == 1
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 6.w,
              ),
              text: 'History',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'person',
                color: _tabController.index == 2
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 6.w,
              ),
              text: 'Profile',
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _handleScanReceiptTap,
        backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onSecondary,
        child: CustomIconWidget(
          iconName: 'qr_code_scanner',
          color: AppTheme.lightTheme.colorScheme.onSecondary,
          size: 7.w,
        ),
      ),
    );
  }
}
