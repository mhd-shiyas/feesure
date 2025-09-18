import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class ScannerOverlayWidget extends StatefulWidget {
  final bool isScanning;
  final VoidCallback? onManualInput;

  const ScannerOverlayWidget({
    Key? key,
    required this.isScanning,
    this.onManualInput,
  }) : super(key: key);

  @override
  State<ScannerOverlayWidget> createState() => _ScannerOverlayWidgetState();
}

class _ScannerOverlayWidgetState extends State<ScannerOverlayWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (widget.isScanning) {
      _animationController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(ScannerOverlayWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isScanning && !oldWidget.isScanning) {
      _animationController.repeat(reverse: true);
    } else if (!widget.isScanning && oldWidget.isScanning) {
      _animationController.stop();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Semi-transparent overlay
        Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.black.withValues(alpha: 0.6),
        ),

        // Scanning frame cutout
        Center(
          child: Container(
            width: 70.w,
            height: 70.w,
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.transparent,
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  border: Border.all(
                    color: Colors.transparent,
                    width: 0,
                  ),
                ),
              ),
            ),
          ),
        ),

        // Create cutout effect
        Center(
          child: Container(
            width: 70.w,
            height: 70.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.transparent,
                width: 0,
              ),
            ),
            child: CustomPaint(
              painter: ScannerFramePainter(
                isScanning: widget.isScanning,
                animation: _pulseAnimation,
              ),
            ),
          ),
        ),

        // Animated corner indicators
        Center(
          child: AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: widget.isScanning ? _pulseAnimation.value : 1.0,
                child: Container(
                  width: 70.w,
                  height: 70.w,
                  child: Stack(
                    children: [
                      // Top-left corner
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color:
                                    AppTheme.lightTheme.colorScheme.secondary,
                                width: 4,
                              ),
                              left: BorderSide(
                                color:
                                    AppTheme.lightTheme.colorScheme.secondary,
                                width: 4,
                              ),
                            ),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                            ),
                          ),
                        ),
                      ),

                      // Top-right corner
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color:
                                    AppTheme.lightTheme.colorScheme.secondary,
                                width: 4,
                              ),
                              right: BorderSide(
                                color:
                                    AppTheme.lightTheme.colorScheme.secondary,
                                width: 4,
                              ),
                            ),
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(16),
                            ),
                          ),
                        ),
                      ),

                      // Bottom-left corner
                      Positioned(
                        bottom: 0,
                        left: 0,
                        child: Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color:
                                    AppTheme.lightTheme.colorScheme.secondary,
                                width: 4,
                              ),
                              left: BorderSide(
                                color:
                                    AppTheme.lightTheme.colorScheme.secondary,
                                width: 4,
                              ),
                            ),
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(16),
                            ),
                          ),
                        ),
                      ),

                      // Bottom-right corner
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color:
                                    AppTheme.lightTheme.colorScheme.secondary,
                                width: 4,
                              ),
                              right: BorderSide(
                                color:
                                    AppTheme.lightTheme.colorScheme.secondary,
                                width: 4,
                              ),
                            ),
                            borderRadius: const BorderRadius.only(
                              bottomRight: Radius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Bottom instruction overlay
        Positioned(
          bottom: 20.h,
          left: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Align QR code within frame',
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 2.h),
                TextButton(
                  onPressed: widget.onManualInput,
                  style: TextButton.styleFrom(
                    backgroundColor: AppTheme.lightTheme.colorScheme.surface
                        .withValues(alpha: 0.9),
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Manual Input',
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ScannerFramePainter extends CustomPainter {
  final bool isScanning;
  final Animation<double> animation;

  ScannerFramePainter({
    required this.isScanning,
    required this.animation,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.transparent
      ..style = PaintingStyle.fill;

    // Create a path for the cutout
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(16),
      ));

    // Create the outer path (full canvas)
    final outerPath = Path()
      ..addRect(
          Rect.fromLTWH(-1000, -1000, size.width + 2000, size.height + 2000));

    // Combine paths to create cutout effect
    final combinedPath =
        Path.combine(PathOperation.difference, outerPath, path);

    canvas.drawPath(combinedPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
