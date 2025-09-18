import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ScannerHeaderWidget extends StatelessWidget {
  final VoidCallback onClose;
  final VoidCallback onFlashlightToggle;
  final bool isFlashlightOn;
  final bool isFlashlightAvailable;

  const ScannerHeaderWidget({
    Key? key,
    required this.onClose,
    required this.onFlashlightToggle,
    required this.isFlashlightOn,
    required this.isFlashlightAvailable,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 1.h,
        left: 4.w,
        right: 4.w,
        bottom: 2.h,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.8),
            Colors.black.withValues(alpha: 0.4),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Close button
          GestureDetector(
            onTap: onClose,
            child: Container(
              width: 10.w,
              height: 10.w,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: 'close',
                  color: Colors.white,
                  size: 6.w,
                ),
              ),
            ),
          ),

          // Title
          Text(
            'Scan QR Code',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),

          // Flashlight toggle button
          isFlashlightAvailable
              ? GestureDetector(
                  onTap: onFlashlightToggle,
                  child: Container(
                    width: 10.w,
                    height: 10.w,
                    decoration: BoxDecoration(
                      color: isFlashlightOn
                          ? AppTheme.lightTheme.colorScheme.secondary
                              .withValues(alpha: 0.8)
                          : Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Center(
                      child: CustomIconWidget(
                        iconName: isFlashlightOn ? 'flash_on' : 'flash_off',
                        color: isFlashlightOn
                            ? AppTheme.lightTheme.colorScheme.onSecondary
                            : Colors.white,
                        size: 6.w,
                      ),
                    ),
                  ),
                )
              : SizedBox(width: 10.w),
        ],
      ),
    );
  }
}
