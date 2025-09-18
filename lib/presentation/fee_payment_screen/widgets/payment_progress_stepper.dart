import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

enum PaymentStep { summary, method, processing, confirmation }

class PaymentProgressStepper extends StatelessWidget {
  final PaymentStep currentStep;

  const PaymentProgressStepper({
    Key? key,
    required this.currentStep,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> steps = [
      {
        'step': PaymentStep.summary,
        'title': 'Summary',
        'icon': 'receipt',
      },
      {
        'step': PaymentStep.method,
        'title': 'Payment',
        'icon': 'payment',
      },
      {
        'step': PaymentStep.processing,
        'title': 'Processing',
        'icon': 'sync',
      },
      {
        'step': PaymentStep.confirmation,
        'title': 'Complete',
        'icon': 'check_circle',
      },
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.shadowColor,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          for (int i = 0; i < steps.length; i++) ...[
            _buildStepIndicator(steps[i], i),
            if (i < steps.length - 1) _buildConnector(i),
          ],
        ],
      ),
    );
  }

  Widget _buildStepIndicator(Map<String, dynamic> stepData, int index) {
    final PaymentStep step = stepData['step'] as PaymentStep;
    final bool isActive = _getStepIndex(currentStep) >= index;
    final bool isCurrent = currentStep == step;

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color: isActive
                  ? AppTheme.lightTheme.primaryColor
                  : AppTheme.lightTheme.colorScheme.surface,
              border: Border.all(
                color: isActive
                    ? AppTheme.lightTheme.primaryColor
                    : AppTheme.lightTheme.dividerColor,
                width: 2,
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: stepData['icon'] as String,
                color: isActive
                    ? AppTheme.lightTheme.colorScheme.onPrimary
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            stepData['title'] as String,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
              color: isActive
                  ? AppTheme.lightTheme.primaryColor
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildConnector(int index) {
    final bool isActive = _getStepIndex(currentStep) > index;

    return Container(
      width: 8.w,
      height: 2,
      margin: EdgeInsets.only(bottom: 4.h),
      decoration: BoxDecoration(
        color: isActive
            ? AppTheme.lightTheme.primaryColor
            : AppTheme.lightTheme.dividerColor,
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }

  int _getStepIndex(PaymentStep step) {
    switch (step) {
      case PaymentStep.summary:
        return 0;
      case PaymentStep.method:
        return 1;
      case PaymentStep.processing:
        return 2;
      case PaymentStep.confirmation:
        return 3;
    }
  }
}
