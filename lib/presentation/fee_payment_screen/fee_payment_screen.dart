import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/card_payment_section.dart';
import './widgets/payment_method_selector.dart';
import './widgets/payment_progress_stepper.dart';
import './widgets/payment_summary_card.dart';
import './widgets/security_indicators.dart';
import './widgets/upi_payment_section.dart';

class FeePaymentScreen extends StatefulWidget {
  const FeePaymentScreen({Key? key}) : super(key: key);

  @override
  State<FeePaymentScreen> createState() => _FeePaymentScreenState();
}

class _FeePaymentScreenState extends State<FeePaymentScreen> {
  PaymentMethod? _selectedPaymentMethod;
  PaymentStep _currentStep = PaymentStep.summary;
  bool _isProcessing = false;
  bool _termsAccepted = false;
  String _upiVpa = '';
  Map<String, String> _cardDetails = {};

  // Mock student data
  final Map<String, dynamic> _studentData = {
    "name": "Sarah Johnson",
    "rollNumber": "CS2021001",
    "department": "Computer Science",
    "semester": "6th Semester",
  };

  // Mock fee data
  final Map<String, dynamic> _feeData = {
    "totalAmount": 2850.00,
    "breakdown": [
      {"type": "Tuition Fee", "amount": 2000.00},
      {"type": "Library Fee", "amount": 200.00},
      {"type": "Lab Fee", "amount": 300.00},
      {"type": "Sports Fee", "amount": 150.00},
      {"type": "Development Fee", "amount": 200.00},
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'Fee Payment',
        style: AppTheme.lightTheme.appBarTheme.titleTextStyle,
      ),
      leading: IconButton(
        onPressed: () => _handleBackNavigation(),
        icon: CustomIconWidget(
          iconName: 'arrow_back',
          color: AppTheme.lightTheme.appBarTheme.foregroundColor!,
          size: 24,
        ),
      ),
      actions: [
        Container(
          margin: EdgeInsets.only(right: 4.w),
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
          decoration: BoxDecoration(
            color: AppTheme.getSuccessColor(true).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomIconWidget(
                iconName: 'security',
                color: AppTheme.getSuccessColor(true),
                size: 16,
              ),
              SizedBox(width: 1.w),
              Text(
                'Secure',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.getSuccessColor(true),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        PaymentProgressStepper(currentStep: _currentStep),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                SizedBox(height: 2.h),
                PaymentSummaryCard(
                  studentData: _studentData,
                  feeData: _feeData,
                ),
                SizedBox(height: 2.h),
                PaymentMethodSelector(
                  selectedMethod: _selectedPaymentMethod,
                  onMethodSelected: _onPaymentMethodSelected,
                ),
                if (_selectedPaymentMethod != null) ...[
                  SizedBox(height: 2.h),
                  _buildPaymentMethodDetails(),
                ],
                SizedBox(height: 2.h),
                SecurityIndicators(),
                SizedBox(height: 2.h),
                _buildTermsAndConditions(),
                SizedBox(height: 10.h), // Space for bottom bar
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodDetails() {
    switch (_selectedPaymentMethod) {
      case PaymentMethod.upi:
        return UpiPaymentSection(
          onVpaChanged: (vpa) {
            setState(() {
              _upiVpa = vpa;
            });
          },
        );
      case PaymentMethod.card:
        return CardPaymentSection(
          onCardDetailsChanged: (details) {
            setState(() {
              _cardDetails = details;
            });
          },
        );
      case PaymentMethod.netBanking:
        return _buildNetBankingSection();
      case PaymentMethod.paypal:
        return _buildPayPalSection();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildNetBankingSection() {
    final List<Map<String, dynamic>> banks = [
      {"name": "State Bank of India", "code": "SBI"},
      {"name": "HDFC Bank", "code": "HDFC"},
      {"name": "ICICI Bank", "code": "ICICI"},
      {"name": "Axis Bank", "code": "AXIS"},
      {"name": "Punjab National Bank", "code": "PNB"},
      {"name": "Bank of Baroda", "code": "BOB"},
    ];

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'account_balance',
                color: AppTheme.lightTheme.primaryColor,
                size: 24,
              ),
              SizedBox(width: 2.w),
              Text(
                'Net Banking',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.primaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            'Select Your Bank',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 1.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 2.w,
              mainAxisSpacing: 1.h,
              childAspectRatio: 3,
            ),
            itemCount: banks.length,
            itemBuilder: (context, index) {
              final bank = banks[index];
              return Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.lightTheme.dividerColor,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: InkWell(
                  onTap: () {
                    // Handle bank selection
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Center(
                    child: Text(
                      bank['name'] as String,
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPayPalSection() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'payment',
                color: AppTheme.lightTheme.primaryColor,
                size: 24,
              ),
              SizedBox(width: 2.w),
              Text(
                'PayPal Payment',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.primaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                CustomIconWidget(
                  iconName: 'account_balance_wallet',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 32,
                ),
                SizedBox(height: 1.h),
                Text(
                  'You will be redirected to PayPal to complete your payment securely',
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsAndConditions() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: _termsAccepted,
            onChanged: (value) {
              setState(() {
                _termsAccepted = value ?? false;
              });
            },
            activeColor: AppTheme.lightTheme.primaryColor,
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _termsAccepted = !_termsAccepted;
                });
              },
              child: Padding(
                padding: EdgeInsets.only(top: 1.5.h),
                child: RichText(
                  text: TextSpan(
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                    children: [
                      const TextSpan(text: 'I agree to the '),
                      TextSpan(
                        text: 'Terms & Conditions',
                        style: TextStyle(
                          color: AppTheme.lightTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: TextStyle(
                          color: AppTheme.lightTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.shadowColor,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '\$${_feeData['totalAmount'].toStringAsFixed(2)}',
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.lightTheme.primaryColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            SizedBox(
              width: double.infinity,
              height: 6.h,
              child: ElevatedButton(
                onPressed: _canProceedToPayment() ? _processPayment : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isProcessing
                      ? AppTheme.lightTheme.colorScheme.onSurfaceVariant
                      : AppTheme.lightTheme.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isProcessing
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppTheme.lightTheme.colorScheme.onPrimary,
                              ),
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Processing...',
                            style: AppTheme.lightTheme.textTheme.titleMedium
                                ?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        'Pay Now',
                        style:
                            AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onPaymentMethodSelected(PaymentMethod method) {
    setState(() {
      _selectedPaymentMethod = method;
      _currentStep = PaymentStep.method;
    });
  }

  bool _canProceedToPayment() {
    if (!_termsAccepted || _selectedPaymentMethod == null || _isProcessing) {
      return false;
    }

    switch (_selectedPaymentMethod) {
      case PaymentMethod.upi:
        return _upiVpa.isNotEmpty && _upiVpa.contains('@');
      case PaymentMethod.card:
        return _cardDetails['cardNumber']?.isNotEmpty == true &&
            _cardDetails['expiry']?.isNotEmpty == true &&
            _cardDetails['cvv']?.isNotEmpty == true &&
            _cardDetails['name']?.isNotEmpty == true;
      case PaymentMethod.netBanking:
      case PaymentMethod.paypal:
        return true;
      default:
        return false;
    }
  }

  Future<void> _processPayment() async {
    setState(() {
      _isProcessing = true;
      _currentStep = PaymentStep.processing;
    });

    try {
      // Simulate payment processing
      await Future.delayed(const Duration(seconds: 3));

      // Check for duplicate payment (mock check)
      final bool isDuplicate = await _checkDuplicatePayment();

      if (isDuplicate) {
        _showErrorDialog('Duplicate Payment',
            'A payment for this fee has already been processed. Please check your payment history.');
        return;
      }

      // Simulate payment gateway integration
      final bool paymentSuccess = await _processPaymentGateway();

      if (paymentSuccess) {
        setState(() {
          _currentStep = PaymentStep.confirmation;
        });

        // Generate receipt and navigate to receipt viewer
        await _generateReceipt();

        if (mounted) {
          Navigator.pushReplacementNamed(context, '/receipt-viewer-screen');
        }
      } else {
        _showErrorDialog('Payment Failed',
            'Your payment could not be processed. Please try again or use a different payment method.');
      }
    } catch (e) {
      _showErrorDialog('Network Error',
          'Unable to connect to payment server. Please check your internet connection and try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<bool> _checkDuplicatePayment() async {
    // Mock duplicate payment check
    await Future.delayed(const Duration(milliseconds: 500));
    return false; // No duplicate found
  }

  Future<bool> _processPaymentGateway() async {
    // Mock payment gateway processing
    await Future.delayed(const Duration(seconds: 2));

    // Simulate different payment outcomes
    switch (_selectedPaymentMethod) {
      case PaymentMethod.upi:
        return _upiVpa.isNotEmpty;
      case PaymentMethod.card:
        return _cardDetails.isNotEmpty;
      case PaymentMethod.netBanking:
      case PaymentMethod.paypal:
        return true;
      default:
        return false;
    }
  }

  Future<void> _generateReceipt() async {
    // Mock receipt generation
    await Future.delayed(const Duration(seconds: 1));
    // In real implementation, this would generate PDF and upload to Firebase Storage
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          title,
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            color: AppTheme.lightTheme.colorScheme.error,
          ),
        ),
        content: Text(
          message,
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'OK',
              style: TextStyle(
                color: AppTheme.lightTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleBackNavigation() {
    if (_isProcessing) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            'Payment in Progress',
            style: AppTheme.lightTheme.textTheme.titleLarge,
          ),
          content: Text(
            'Your payment is being processed. Are you sure you want to cancel?',
            style: AppTheme.lightTheme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Stay',
                style: TextStyle(
                  color: AppTheme.lightTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel Payment',
                style: TextStyle(
                  color: AppTheme.lightTheme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }
}
