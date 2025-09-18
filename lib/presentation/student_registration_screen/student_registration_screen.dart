// import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:provider/provider.dart';

import '../../core/app_export.dart';
import 'controller/student_registration_controller.dart';
import './widgets/custom_text_field_widget.dart';
import './widgets/department_dropdown_widget.dart';
// import './widgets/profile_photo_widget.dart';
import './widgets/registration_progress_widget.dart';
import './widgets/semester_selection_widget.dart';

class StudentRegistrationScreen extends StatefulWidget {
  const StudentRegistrationScreen({Key? key}) : super(key: key);

  @override
  State<StudentRegistrationScreen> createState() =>
      _StudentRegistrationScreenState();
}

class _StudentRegistrationScreenState extends State<StudentRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Form controllers
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _rollNumberController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Form state
  String? _selectedDepartment;
  int? _selectedSemester;
  // XFile? _profileImage;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;

  // Validation errors
  String? _fullNameError;
  String? _emailError;
  String? _rollNumberError;
  String? _departmentError;
  String? _semesterError;
  String? _passwordError;
  String? _confirmPasswordError;

  // Validation moved to provider

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _rollNumberController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _validateFullName() {
    final controller = context.read<StudentRegistrationController>();
    setState(() {
      _fullNameError = controller.validateFullName(_fullNameController.text);
    });
  }

  void _validateEmail() {
    final controller = context.read<StudentRegistrationController>();
    setState(() {
      _emailError = controller.validateEmail(_emailController.text);
    });
  }

  void _validateRollNumber() {
    final controller = context.read<StudentRegistrationController>();
    setState(() {
      _rollNumberError =
          controller.validateRollNumber(_rollNumberController.text);
    });
  }

  void _validateDepartment() {
    final controller = context.read<StudentRegistrationController>();
    setState(() {
      _departmentError = controller.validateDepartment(_selectedDepartment);
    });
  }

  void _validateSemester() {
    final controller = context.read<StudentRegistrationController>();
    setState(() {
      _semesterError = controller.validateSemester(_selectedSemester);
    });
  }

  void _validatePassword() {
    final controller = context.read<StudentRegistrationController>();
    setState(() {
      _passwordError = controller.validatePassword(_passwordController.text);
    });
  }

  void _validateConfirmPassword() {
    final controller = context.read<StudentRegistrationController>();
    setState(() {
      _confirmPasswordError = controller.validateConfirmPassword(
        _confirmPasswordController.text,
        _passwordController.text,
      );
    });
  }

  bool _isFormValid() {
    final c = context.read<StudentRegistrationController>();
    return c.isFormValid(
      fullName: _fullNameController.text,
      email: _emailController.text,
      rollNumber: _rollNumberController.text,
      department: _selectedDepartment,
      semester: _selectedSemester,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      fullNameError: _fullNameError,
      emailError: _emailError,
      rollError: _rollNumberError,
      departmentError: _departmentError,
      semesterError: _semesterError,
      passwordError: _passwordError,
      confirmError: _confirmPasswordError,
    );
  }

  Future<void> _createAccount() async {
    // Validate all fields
    _validateFullName();
    _validateEmail();
    _validateRollNumber();
    _validateDepartment();
    _validateSemester();
    _validatePassword();
    _validateConfirmPassword();

    if (!_isFormValid()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate Firebase Authentication and Firestore operations
      await Future.delayed(const Duration(seconds: 2));

      // Mock error scenarios for demonstration
      final email = _emailController.text.trim().toLowerCase();
      if (email == 'existing@student.college.edu') {
        throw Exception('Email already exists');
      }

      // Show success dialog
      if (mounted) {
        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog(e.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'check_circle',
              color: AppTheme.getSuccessColor(true),
              size: 6.w,
            ),
            SizedBox(width: 3.w),
            Text(
              'Success!',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: AppTheme.getSuccessColor(true),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        content: Text(
          'Your account has been created successfully. You can now access your student dashboard.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(context, '/student-dashboard');
            },
            child: Text('Continue to Dashboard'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String error) {
    String userFriendlyError = 'Registration failed. Please try again.';

    if (error.contains('Email already exists')) {
      userFriendlyError =
          'This email is already registered. Please use a different email or try logging in.';
    } else if (error.contains('weak password')) {
      userFriendlyError =
          'Password is too weak. Please choose a stronger password.';
    } else if (error.contains('network')) {
      userFriendlyError =
          'Network error. Please check your connection and try again.';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'error',
              color: AppTheme.lightTheme.colorScheme.error,
              size: 6.w,
            ),
            SizedBox(width: 3.w),
            Text(
              'Registration Failed',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        content: Text(
          userFriendlyError,
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  int _getCurrentStep() {
    if (_fullNameController.text.isEmpty) return 1;
    if (_emailController.text.isEmpty) return 2;
    if (_rollNumberController.text.isEmpty) return 3;
    if (_selectedDepartment == null) return 4;
    if (_selectedSemester == null) return 5;
    if (_passwordController.text.isEmpty) return 6;
    if (_confirmPasswordController.text.isEmpty) return 7;
    return 8;
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<StudentRegistrationController>(
        create: (_) => StudentRegistrationController(),
        child: Scaffold(
          backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
            elevation: 0,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: CustomIconWidget(
                iconName: 'arrow_back',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 6.w,
              ),
            ),
            title: Text(
              'Create Account',
              style: AppTheme.lightTheme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700, fontSize: 20),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Column(
              children: [
                RegistrationProgressWidget(
                  currentStep: _getCurrentStep(),
                  totalSteps: 8,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // SizedBox(height: 2.h),

                          // // Profile Photo Section
                          // Center(
                          //   child: ProfilePhotoWidget(
                          //     onImageSelected: (image) {
                          //       setState(() {
                          //         _profileImage = image;
                          //       });
                          //     },
                          //   ),
                          // ),

                          SizedBox(height: 4.h),

                          // Full Name Field
                          CustomTextFieldWidget(
                            label: 'Full Name',
                            hint: 'Enter your full name',
                            controller: _fullNameController,
                            keyboardType: TextInputType.name,
                            isRequired: true,
                            errorText: _fullNameError,
                            onChanged: (_) => _validateFullName(),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z\s]')),
                            ],
                          ),

                          SizedBox(height: 3.h),

                          // College Email Field
                          CustomTextFieldWidget(
                            label: 'Email',
                            hint: 'Enter your email address',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            isRequired: true,
                            errorText: _emailError,
                            onChanged: (_) => _validateEmail(),
                            helperText: 'Use your official email address',
                          ),

                          SizedBox(height: 3.h),

                          // Roll Number Field
                          CustomTextFieldWidget(
                            label: 'Roll Number',
                            hint: 'Enter your roll number',
                            controller: _rollNumberController,
                            keyboardType: TextInputType.text,
                            isRequired: true,
                            errorText: _rollNumberError,
                            onChanged: (_) => _validateRollNumber(),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[A-Za-z0-9]')),
                              TextInputFormatter.withFunction(
                                  (oldValue, newValue) {
                                return newValue.copyWith(
                                    text: newValue.text.toUpperCase());
                              }),
                            ],
                          ),

                          SizedBox(height: 3.h),

                          // Department Dropdown
                          DepartmentDropdownWidget(
                            selectedDepartment: _selectedDepartment,
                            onDepartmentChanged: (department) {
                              setState(() {
                                _selectedDepartment = department;
                              });
                              _validateDepartment();
                            },
                            errorText: _departmentError,
                          ),

                          SizedBox(height: 3.h),

                          // Semester Selection
                          SemesterSelectionWidget(
                            selectedSemester: _selectedSemester,
                            onSemesterChanged: (semester) {
                              setState(() {
                                _selectedSemester = semester;
                              });
                              _validateSemester();
                            },
                            errorText: _semesterError,
                          ),

                          SizedBox(height: 3.h),

                          // Password Field
                          CustomTextFieldWidget(
                            label: 'Password',
                            hint: 'Create a strong password',
                            controller: _passwordController,
                            keyboardType: TextInputType.visiblePassword,
                            isRequired: true,
                            obscureText: !_isPasswordVisible,
                            errorText: _passwordError,
                            onChanged: (_) => _validatePassword(),
                            helperText:
                                'At least 8 characters with uppercase, lowercase, and number',
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
                              icon: CustomIconWidget(
                                iconName: _isPasswordVisible
                                    ? 'visibility_off'
                                    : 'visibility',
                                color: AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant,
                                size: 5.w,
                              ),
                            ),
                          ),

                          SizedBox(height: 3.h),

                          // Confirm Password Field
                          CustomTextFieldWidget(
                            label: 'Confirm Password',
                            hint: 'Re-enter your password',
                            controller: _confirmPasswordController,
                            keyboardType: TextInputType.visiblePassword,
                            isRequired: true,
                            obscureText: !_isConfirmPasswordVisible,
                            errorText: _confirmPasswordError,
                            onChanged: (_) => _validateConfirmPassword(),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _isConfirmPasswordVisible =
                                      !_isConfirmPasswordVisible;
                                });
                              },
                              icon: CustomIconWidget(
                                iconName: _isConfirmPasswordVisible
                                    ? 'visibility_off'
                                    : 'visibility',
                                color: AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant,
                                size: 5.w,
                              ),
                            ),
                          ),

                          SizedBox(height: 6.h),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom Create Account Button
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.scaffoldBackgroundColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed:
                        _isLoading || !_isFormValid() ? null : _createAccount,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isFormValid()
                          ? AppTheme.lightTheme.primaryColor
                          : AppTheme.lightTheme.colorScheme.outline,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: _isFormValid() ? 2 : 0,
                    ),
                    child: _isLoading
                        ? SizedBox(
                            height: 5.w,
                            width: 5.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            'Create Account',
                            style: AppTheme.lightTheme.textTheme.titleMedium
                                ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
