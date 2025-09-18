import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class UpiPaymentSection extends StatefulWidget {
  final Function(String) onVpaChanged;

  const UpiPaymentSection({
    Key? key,
    required this.onVpaChanged,
  }) : super(key: key);

  @override
  State<UpiPaymentSection> createState() => _UpiPaymentSectionState();
}

class _UpiPaymentSectionState extends State<UpiPaymentSection> {
  final TextEditingController _vpaController = TextEditingController();
  String? _selectedUpiApp;

  final List<Map<String, dynamic>> upiApps = [
    {
      'name': 'Google Pay',
      'id': 'googlepay',
      'icon': 'account_balance_wallet',
    },
    {
      'name': 'PhonePe',
      'id': 'phonepe',
      'icon': 'phone_android',
    },
    {
      'name': 'Paytm',
      'id': 'paytm',
      'icon': 'payment',
    },
    {
      'name': 'BHIM',
      'id': 'bhim',
      'icon': 'account_balance',
    },
  ];

  @override
  void dispose() {
    _vpaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          Text(
            'UPI Payment',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.primaryColor,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            'Quick Select UPI App',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 1.h),
          _buildUpiAppSelector(),
          SizedBox(height: 3.h),
          Text(
            'Or Enter UPI ID',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 1.h),
          _buildVpaInput(),
        ],
      ),
    );
  }

  Widget _buildUpiAppSelector() {
    return Wrap(
      spacing: 2.w,
      runSpacing: 1.h,
      children: upiApps.map((app) => _buildUpiAppButton(app)).toList(),
    );
  }

  Widget _buildUpiAppButton(Map<String, dynamic> app) {
    final bool isSelected = _selectedUpiApp == app['id'];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedUpiApp = isSelected ? null : app['id'] as String;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1)
              : AppTheme.lightTheme.colorScheme.surface,
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.primaryColor
                : AppTheme.lightTheme.dividerColor,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: app['icon'] as String,
              color: isSelected
                  ? AppTheme.lightTheme.primaryColor
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text(
              app['name'] as String,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? AppTheme.lightTheme.primaryColor
                    : AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVpaInput() {
    return TextFormField(
      controller: _vpaController,
      keyboardType: TextInputType.emailAddress,
      onChanged: widget.onVpaChanged,
      decoration: InputDecoration(
        hintText: 'Enter UPI ID (e.g., user@paytm)',
        prefixIcon: Padding(
          padding: EdgeInsets.all(3.w),
          child: CustomIconWidget(
            iconName: 'alternate_email',
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 20,
          ),
        ),
        suffixIcon: _vpaController.text.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _vpaController.clear();
                  widget.onVpaChanged('');
                },
                icon: CustomIconWidget(
                  iconName: 'clear',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
              )
            : null,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter UPI ID';
        }
        if (!value.contains('@')) {
          return 'Please enter a valid UPI ID';
        }
        return null;
      },
    );
  }
}
