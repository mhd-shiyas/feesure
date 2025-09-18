// import 'package:camera/camera.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// // import 'package:image_cropper/image_cropper.dart';
// // import 'package:image_picker/image_picker.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:sizer/sizer.dart';

// import '../../../core/app_export.dart';

// class ProfilePhotoWidget extends StatefulWidget {
//   final Function(XFile?) onImageSelected;

//   const ProfilePhotoWidget({
//     Key? key,
//     required this.onImageSelected,
//   }) : super(key: key);

//   @override
//   State<ProfilePhotoWidget> createState() => _ProfilePhotoWidgetState();
// }

// class _ProfilePhotoWidgetState extends State<ProfilePhotoWidget> {
//   XFile? _selectedImage;
//   CameraController? _cameraController;
//   List<CameraDescription> _cameras = [];
//   bool _isCameraInitialized = false;
//   bool _showCamera = false;
//   final ImagePicker _imagePicker = ImagePicker();

//   @override
//   void initState() {
//     super.initState();
//     _initializeCamera();
//   }

//   @override
//   void dispose() {
//     _cameraController?.dispose();
//     super.dispose();
//   }

//   Future<bool> _requestCameraPermission() async {
//     if (kIsWeb) return true;
//     return (await Permission.camera.request()).isGranted;
//   }

//   Future<void> _initializeCamera() async {
//     try {
//       _cameras = await availableCameras();
//       if (_cameras.isNotEmpty) {
//         final camera = kIsWeb
//             ? _cameras.firstWhere(
//                 (c) => c.lensDirection == CameraLensDirection.front,
//                 orElse: () => _cameras.first)
//             : _cameras.firstWhere(
//                 (c) => c.lensDirection == CameraLensDirection.back,
//                 orElse: () => _cameras.first);

//         _cameraController = CameraController(
//             camera, kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high);

//         await _cameraController!.initialize();
//         await _applySettings();

//         if (mounted) {
//           setState(() {
//             _isCameraInitialized = true;
//           });
//         }
//       }
//     } catch (e) {
//       debugPrint('Camera initialization error: $e');
//     }
//   }

//   Future<void> _applySettings() async {
//     if (_cameraController == null) return;

//     try {
//       await _cameraController!.setFocusMode(FocusMode.auto);
//     } catch (e) {
//       debugPrint('Focus mode error: $e');
//     }

//     if (!kIsWeb) {
//       try {
//         await _cameraController!.setFlashMode(FlashMode.auto);
//       } catch (e) {
//         debugPrint('Flash mode error: $e');
//       }
//     }
//   }

//   Future<void> _capturePhoto() async {
//     if (_cameraController == null || !_cameraController!.value.isInitialized)
//       return;

//     try {
//       final XFile photo = await _cameraController!.takePicture();
//       final croppedFile = await _cropImage(photo);

//       setState(() {
//         _selectedImage = croppedFile ?? photo;
//         _showCamera = false;
//       });

//       widget.onImageSelected(_selectedImage);
//     } catch (e) {
//       debugPrint('Photo capture error: $e');
//     }
//   }

//   Future<void> _selectFromGallery() async {
//     try {
//       final XFile? image = await _imagePicker.pickImage(
//         source: ImageSource.gallery,
//         maxWidth: 800,
//         maxHeight: 800,
//         imageQuality: 85,
//       );

//       if (image != null) {
//         final croppedFile = await _cropImage(image);

//         setState(() {
//           _selectedImage = croppedFile ?? image;
//         });

//         widget.onImageSelected(_selectedImage);
//       }
//     } catch (e) {
//       debugPrint('Gallery selection error: $e');
//     }
//   }

//   Future<XFile?> _cropImage(XFile imageFile) async {
//     if (kIsWeb) return imageFile;

//     try {
//       final croppedFile = await ImageCropper().cropImage(
//         sourcePath: imageFile.path,
//         aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
//         uiSettings: [
//           AndroidUiSettings(
//             toolbarTitle: 'Crop Profile Photo',
//             toolbarColor: AppTheme.lightTheme.primaryColor,
//             toolbarWidgetColor: Colors.white,
//             initAspectRatio: CropAspectRatioPreset.square,
//             lockAspectRatio: true,
//           ),
//           IOSUiSettings(
//             title: 'Crop Profile Photo',
//             aspectRatioLockEnabled: true,
//             resetAspectRatioEnabled: false,
//           ),
//         ],
//       );

//       return croppedFile != null ? XFile(croppedFile.path) : null;
//     } catch (e) {
//       debugPrint('Image cropping error: $e');
//       return imageFile;
//     }
//   }

//   Future<void> _showCameraView() async {
//     final hasPermission = await _requestCameraPermission();
//     if (hasPermission && _isCameraInitialized) {
//       setState(() {
//         _showCamera = true;
//       });
//     }
//   }

//   void _showImageSourceDialog() {
//     showModalBottomSheet(
//       context: context,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//       ),
//       builder: (context) => Container(
//         padding: EdgeInsets.all(4.w),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: 12.w,
//               height: 0.5.h,
//               decoration: BoxDecoration(
//                 color: AppTheme.lightTheme.colorScheme.outline,
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),
//             SizedBox(height: 2.h),
//             Text(
//               'Select Profile Photo',
//               style: AppTheme.lightTheme.textTheme.titleMedium,
//             ),
//             SizedBox(height: 3.h),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 _buildSourceOption(
//                   icon: 'camera_alt',
//                   label: 'Camera',
//                   onTap: () {
//                     Navigator.pop(context);
//                     _showCameraView();
//                   },
//                 ),
//                 _buildSourceOption(
//                   icon: 'photo_library',
//                   label: 'Gallery',
//                   onTap: () {
//                     Navigator.pop(context);
//                     _selectFromGallery();
//                   },
//                 ),
//               ],
//             ),
//             SizedBox(height: 2.h),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSourceOption({
//     required String icon,
//     required String label,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 6.w),
//         decoration: BoxDecoration(
//           color: AppTheme.lightTheme.colorScheme.surface,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(
//             color: AppTheme.lightTheme.colorScheme.outline,
//             width: 1,
//           ),
//         ),
//         child: Column(
//           children: [
//             CustomIconWidget(
//               iconName: icon,
//               size: 8.w,
//               color: AppTheme.lightTheme.primaryColor,
//             ),
//             SizedBox(height: 1.h),
//             Text(
//               label,
//               style: AppTheme.lightTheme.textTheme.bodyMedium,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_showCamera && _isCameraInitialized && _cameraController != null) {
//       return Container(
//         height: 50.h,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(16),
//           color: Colors.black,
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(16),
//           child: Stack(
//             children: [
//               Positioned.fill(
//                 child: CameraPreview(_cameraController!),
//               ),
//               Positioned(
//                 top: 2.h,
//                 right: 4.w,
//                 child: GestureDetector(
//                   onTap: () => setState(() => _showCamera = false),
//                   child: Container(
//                     padding: EdgeInsets.all(2.w),
//                     decoration: BoxDecoration(
//                       color: Colors.black.withValues(alpha: 0.5),
//                       shape: BoxShape.circle,
//                     ),
//                     child: CustomIconWidget(
//                       iconName: 'close',
//                       color: Colors.white,
//                       size: 6.w,
//                     ),
//                   ),
//                 ),
//               ),
//               Positioned(
//                 bottom: 4.h,
//                 left: 0,
//                 right: 0,
//                 child: Center(
//                   child: GestureDetector(
//                     onTap: _capturePhoto,
//                     child: Container(
//                       width: 20.w,
//                       height: 20.w,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: Colors.white,
//                         border: Border.all(
//                           color: AppTheme.lightTheme.primaryColor,
//                           width: 4,
//                         ),
//                       ),
//                       child: CustomIconWidget(
//                         iconName: 'camera_alt',
//                         color: AppTheme.lightTheme.primaryColor,
//                         size: 8.w,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return Column(
//       children: [
//         GestureDetector(
//           onTap: _showImageSourceDialog,
//           child: Container(
//             width: 30.w,
//             height: 30.w,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: AppTheme.lightTheme.colorScheme.surface,
//               border: Border.all(
//                 color: AppTheme.lightTheme.colorScheme.outline,
//                 width: 2,
//               ),
//             ),
//             child: _selectedImage != null
//                 ? ClipOval(
//                     child: kIsWeb
//                         ? Image.network(
//                             _selectedImage!.path,
//                             fit: BoxFit.cover,
//                             width: 30.w,
//                             height: 30.w,
//                           )
//                         : CustomImageWidget(
//                             imageUrl: _selectedImage!.path,
//                             width: 30.w,
//                             height: 30.w,
//                             fit: BoxFit.cover,
//                           ),
//                   )
//                 : Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       CustomIconWidget(
//                         iconName: 'add_a_photo',
//                         size: 10.w,
//                         color: AppTheme.lightTheme.colorScheme.outline,
//                       ),
//                       SizedBox(height: 1.h),
//                       Text(
//                         'Add Photo',
//                         style:
//                             AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
//                           color: AppTheme.lightTheme.colorScheme.outline,
//                         ),
//                       ),
//                     ],
//                   ),
//           ),
//         ),
//         SizedBox(height: 1.h),
//         Text(
//           'Profile Photo',
//           style: AppTheme.lightTheme.textTheme.bodyMedium,
//         ),
//         if (_selectedImage != null) ...[
//           SizedBox(height: 1.h),
//           TextButton(
//             onPressed: () {
//               setState(() {
//                 _selectedImage = null;
//               });
//               widget.onImageSelected(null);
//             },
//             child: Text(
//               'Remove Photo',
//               style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
//                 color: AppTheme.lightTheme.colorScheme.error,
//               ),
//             ),
//           ),
//         ],
//       ],
//     );
//   }
// }
