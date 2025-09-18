import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class VerificationStatusWidget extends StatelessWidget {
  final bool isVerified;
  final String? errorMessage;
  final VoidCallback? onRetry;

  const VerificationStatusWidget({
    Key? key,
    required this.isVerified,
    this.errorMessage,
    this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: EdgeInsets.all(4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getBorderColor(),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: _getIconBackgroundColor(),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CustomIconWidget(
                  iconName: _getIconName(),
                  color: _getIconColor(),
                  size: 24,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getStatusTitle(),
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _getTextColor(),
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      _getStatusMessage(),
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: _getTextColor().withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!isVerified && onRetry != null) ...[
            SizedBox(height: 2.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onRetry,
                icon: CustomIconWidget(
                  iconName: 'refresh',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 18,
                ),
                label: Text(
                  'Retry Verification',
                  style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  side: BorderSide(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getBackgroundColor() {
    if (isVerified) {
      return AppTheme.getSuccessColor(true).withValues(alpha: 0.1);
    } else {
      return AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.1);
    }
  }

  Color _getBorderColor() {
    if (isVerified) {
      return AppTheme.getSuccessColor(true);
    } else {
      return AppTheme.lightTheme.colorScheme.error;
    }
  }

  Color _getIconBackgroundColor() {
    if (isVerified) {
      return AppTheme.getSuccessColor(true);
    } else {
      return AppTheme.lightTheme.colorScheme.error;
    }
  }

  Color _getIconColor() {
    return Colors.white;
  }

  Color _getTextColor() {
    if (isVerified) {
      return AppTheme.getSuccessColor(true);
    } else {
      return AppTheme.lightTheme.colorScheme.error;
    }
  }

  String _getIconName() {
    if (isVerified) {
      return 'check_circle';
    } else {
      return 'error';
    }
  }

  String _getStatusTitle() {
    if (isVerified) {
      return 'Receipt Verified';
    } else {
      return 'Verification Failed';
    }
  }

  String _getStatusMessage() {
    if (isVerified) {
      return 'This receipt is authentic and has been successfully verified.';
    } else {
      return errorMessage ??
          'Unable to verify receipt authenticity. Please try again.';
    }
  }
}
