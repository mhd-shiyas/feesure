import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class SemesterSelectionWidget extends StatelessWidget {
  final int? selectedSemester;
  final Function(int?) onSemesterChanged;
  final String? errorText;

  const SemesterSelectionWidget({
    Key? key,
    this.selectedSemester,
    required this.onSemesterChanged,
    this.errorText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Semester *',
          style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 1.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(1.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            // border: Border.all(
            //   color: errorText != null
            //       ? AppTheme.lightTheme.colorScheme.error
            //       : AppTheme.lightTheme.colorScheme.outline,
            //   width: 1,
            // ),
            color: AppTheme.lightTheme.colorScheme.surface,
          ),
          child: Wrap(
            spacing: 2.w,
            runSpacing: 1.h,
            children: List.generate(8, (index) {
              final semester = index + 1;
              final isSelected = selectedSemester == semester;

              return GestureDetector(
                onTap: () => onSemesterChanged(semester),
                child: Container(
                  width: 20.w,
                  height: 6.h,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.lightTheme.primaryColor
                        : AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.lightTheme.primaryColor
                          : AppTheme.lightTheme.colorScheme.outline,
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$semester',
                          style: AppTheme.lightTheme.textTheme.titleMedium
                              ?.copyWith(
                            color: isSelected
                                ? Colors.white
                                : AppTheme.lightTheme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _getSemesterSuffix(semester),
                          style:
                              AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.8)
                                : AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant,
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        if (errorText != null) ...[
          SizedBox(height: 0.5.h),
          Padding(
            padding: EdgeInsets.only(left: 4.w),
            child: Text(
              errorText!,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _getSemesterSuffix(int semester) {
    switch (semester) {
      case 1:
        return '1st';
      case 2:
        return '2nd';
      case 3:
        return '3rd';
      default:
        return '${semester}th';
    }
  }
}
