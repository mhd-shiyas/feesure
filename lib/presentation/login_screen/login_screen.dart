import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_signin_button/flutter_signin_button.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import 'controller/login_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _isStudentRole = true;
  String? _emailError;
  String? _passwordError;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Mock credentials for testing
  final Map<String, Map<String, String>> _mockCredentials = {
    'student': {
      'email': 'student@college.edu',
      'password': 'student123',
    },
    'admin': {
      'email': 'admin@college.edu',
      'password': 'admin123',
    }
  };

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final controller = context.read<LoginController>();
    return controller.validateEmail(value);
  }

  String? _validatePassword(String? value) {
    final controller = context.read<LoginController>();
    return controller.validatePassword(value);
  }

  bool get _isFormValid {
    return _emailController.text.isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        _validateEmail(_emailController.text) == null &&
        _validatePassword(_passwordController.text) == null;
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _emailError = null;
      _passwordError = null;
    });

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    try {
      final roleKey = _isStudentRole ? 'student' : 'admin';
      final expectedEmail = _mockCredentials[roleKey]!['email']!;
      final expectedPassword = _mockCredentials[roleKey]!['password']!;

      if (_emailController.text.trim() == expectedEmail &&
          _passwordController.text == expectedPassword) {
        // Success haptic feedback
        if (!kIsWeb) {
          HapticFeedback.lightImpact();
        }

        // Navigate based on role
        if (_isStudentRole) {
          Navigator.pushReplacementNamed(context, '/student-dashboard');
        } else {
          // Navigate to admin dashboard when available
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Admin login successful!'),
              backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
            ),
          );
        }
      } else {
        setState(() {
          _emailError = 'Invalid credentials';
          _passwordError = 'Please check your email and password';
        });
      }
    } catch (e) {
      setState(() {
        _emailError = 'Network error occurred';
        _passwordError = 'Please try again later';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Future<void> _handleGoogleSignIn() async {
  //   setState(() {
  //     _isLoading = true;
  //   });

  //   // Simulate Google Sign-In process
  //   await Future.delayed(const Duration(seconds: 2));

  //   try {
  //     // Mock successful Google Sign-In
  //     if (!kIsWeb) {
  //       HapticFeedback.lightImpact();
  //     }

  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text('Google Sign-In successful!'),
  //         backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
  //       ),
  //     );

  //     // Navigate to student dashboard by default for Google Sign-In
  //     Navigator.pushReplacementNamed(context, '/student-dashboard');
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text('Google Sign-In failed. Please try again.'),
  //         backgroundColor: AppTheme.lightTheme.colorScheme.error,
  //       ),
  //     );
  //   } finally {
  //     setState(() {
  //       _isLoading = false;
  //     });
  //   }
  // }

  void _handleForgotPassword() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Forgot Password'),
        content: Text(
            'Password reset functionality will be available soon. Please contact your administrator.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _handleRegister() {
    Navigator.pushNamed(context, '/student-registration-screen');
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LoginController>(
      create: (_) => LoginController(),
      child: Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        body: SafeArea(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top,
                ),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            SizedBox(height: 3.h),
                            _buildLogo(),
                          ],
                        ),
                        Padding(
                          padding:
                              EdgeInsetsGeometry.symmetric(horizontal: 6.w),
                          child: Column(
                            children: [
                              _buildRoleSelector(),
                              SizedBox(height: 4.h),
                              _buildLoginForm(),
                              SizedBox(height: 3.h),
                              _buildForgotPasswordLink(),
                              SizedBox(height: 4.h),
                              _buildLoginButton(),
                              SizedBox(height: 3.h),
                              // _buildDivider(),
                              // SizedBox(height: 3.h),
                              // _buildGoogleSignInButton(),
                              // SizedBox(height: 4.h),
                              _buildRegisterLink(),
                              SizedBox(height: 4.h),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      // width: MediaQuery.of(context).size.width,
      // height: 25.w,
      // decoration: BoxDecoration(
      //   color: AppTheme.lightTheme.colorScheme.primary,
      //   borderRadius: BorderRadius.circular(20),
      //   boxShadow: [
      //     BoxShadow(
      //       color:
      //           AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.3),
      //       blurRadius: 20,
      //       offset: const Offset(0, 10),
      //     ),
      //   ],
      // ),
      child: Image.asset(
        'assets/images/feesureLogo.png',
        width: MediaQuery.of(context).size.width,
        height: 220,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isStudentRole = true),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                decoration: BoxDecoration(
                  color: _isStudentRole
                      ? AppTheme.lightTheme.colorScheme.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomIconWidget(
                      iconName: 'person',
                      color: _isStudentRole
                          ? AppTheme.lightTheme.colorScheme.onPrimary
                          : AppTheme.lightTheme.colorScheme.onSurface,
                      size: 5.w,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Student',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        color: _isStudentRole
                            ? AppTheme.lightTheme.colorScheme.onPrimary
                            : AppTheme.lightTheme.colorScheme.onSurface,
                        fontWeight:
                            _isStudentRole ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isStudentRole = false),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                decoration: BoxDecoration(
                  color: !_isStudentRole
                      ? AppTheme.lightTheme.colorScheme.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomIconWidget(
                      iconName: 'admin_panel_settings',
                      color: !_isStudentRole
                          ? AppTheme.lightTheme.colorScheme.onPrimary
                          : AppTheme.lightTheme.colorScheme.onSurface,
                      size: 5.w,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Admin',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        color: !_isStudentRole
                            ? AppTheme.lightTheme.colorScheme.onPrimary
                            : AppTheme.lightTheme.colorScheme.onSurface,
                        fontWeight:
                            !_isStudentRole ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          _buildEmailField(),
          SizedBox(height: 3.h),
          _buildPasswordField(),
        ],
      ),
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          validator: _validateEmail,
          onChanged: (value) {
            setState(() {
              _emailError = null;
            });
          },
          decoration: InputDecoration(
            labelText: 'Email Address',
            hintText: 'Enter your college email',
            prefixIcon: Padding(
              padding: EdgeInsets.all(3.w),
              child: CustomIconWidget(
                iconName: 'email',
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 5.w,
              ),
            ),
            errorText: _emailError,
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          textInputAction: TextInputAction.done,
          validator: _validatePassword,
          onChanged: (value) {
            setState(() {
              _passwordError = null;
            });
          },
          onFieldSubmitted: (_) {
            if (_isFormValid && !_isLoading) {
              _handleLogin();
            }
          },
          decoration: InputDecoration(
            labelText: 'Password',
            hintText: 'Enter your password',
            prefixIcon: Padding(
              padding: EdgeInsets.all(3.w),
              child: CustomIconWidget(
                iconName: 'lock',
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 5.w,
              ),
            ),
            suffixIcon: GestureDetector(
              onTap: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
              child: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName:
                      _isPasswordVisible ? 'visibility_off' : 'visibility',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 5.w,
                ),
              ),
            ),
            errorText: _passwordError,
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildForgotPasswordLink() {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: _handleForgotPassword,
        child: Text(
          'Forgot Password?',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 6.h,
      child: ElevatedButton(
        onPressed: (_isFormValid && !_isLoading)
            ? () async {
                final ok = await context
                    .read<LoginController>()
                    .submit(isStudentRole: _isStudentRole);
                if (ok) {
                  Navigator.pushReplacementNamed(context, '/student-dashboard');
                }
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.lightTheme.colorScheme.primary,
          disabledBackgroundColor:
              AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: _isFormValid ? 4 : 0,
        ),
        child: _isLoading
            ? SizedBox(
                width: 5.w,
                height: 5.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.lightTheme.colorScheme.onPrimary,
                  ),
                ),
              )
            : Text(
                'Login',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  color: _isFormValid
                      ? AppTheme.lightTheme.colorScheme.onPrimary
                      : AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.5),
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  // Widget _buildDivider() {
  //   return Row(
  //     children: [
  //       Expanded(
  //         child: Divider(
  //           color:
  //               AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
  //           thickness: 1,
  //         ),
  //       ),
  //       Padding(
  //         padding: EdgeInsets.symmetric(horizontal: 4.w),
  //         child: Text(
  //           'OR',
  //           style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
  //             color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
  //             fontWeight: FontWeight.w500,
  //           ),
  //         ),
  //       ),
  //       Expanded(
  //         child: Divider(
  //           color:
  //               AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
  //           thickness: 1,
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // Widget _buildGoogleSignInButton() {
  //   return SizedBox(
  //     width: double.infinity,
  //     height: 6.h,
  //     child: SignInButton(
  //       Buttons.Google,
  //       text: "Continue with Google",
  //       onPressed: _isLoading ? null : _handleGoogleSignIn,
  //       shape: RoundedRectangleBorder(
  //         borderRadius: BorderRadius.circular(12),
  //       ),
  //       elevation: 2,
  //     ),
  //   );
  // }

  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account? ",
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
        ),
        GestureDetector(
          onTap: _handleRegister,
          child: Text(
            'Register',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
