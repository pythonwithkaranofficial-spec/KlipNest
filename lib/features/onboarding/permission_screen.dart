import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:klipnest/core/theme/app_colors.dart';
import 'package:klipnest/core/theme/app_text_styles.dart';
import 'package:klipnest/core/constants/app_constants.dart';

/// Permission screen — shown only on first launch
class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  bool _storageGranted = false;
  bool _isRequesting = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final granted = await _isStorageGranted();
    if (mounted) setState(() => _storageGranted = granted);
  }

  /// Check if we have the storage access needed to read WhatsApp folders.
  /// On Android 11+ (API 30), MANAGE_EXTERNAL_STORAGE is required to access
  /// Android/media/com.whatsapp/ directories. Granular media perms alone
  /// are NOT sufficient.
  Future<bool> _isStorageGranted() async {
    if (!Platform.isAndroid) return true;

    // Android 11+ needs MANAGE_EXTERNAL_STORAGE for WhatsApp media path
    if (await Permission.manageExternalStorage.isGranted) return true;

    // Fallback: check legacy storage (Android 10 and below)
    return await Permission.storage.isGranted;
  }

  Future<void> _requestPermissions() async {
    setState(() => _isRequesting = true);

    if (!_storageGranted) {
      // Request MANAGE_EXTERNAL_STORAGE for Android 11+
      final status = await Permission.manageExternalStorage.request();

      if (!status.isGranted) {
        // Fallback to granular media perms (won't access .Statuses but try)
        await [Permission.videos, Permission.photos].request();
        await Permission.storage.request();
      }
    }

    await _checkPermissions();
    setState(() => _isRequesting = false);

    // Mark onboarding as completed so it never shows again
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);

    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  Future<void> _skip() async {
    // Mark onboarding completed even on skip
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              // Logo
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                ),
                child: ClipOval(
                  child: Image.asset('assets/images/logo.png', fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 36)),
                ),
              ),
              const SizedBox(height: 24),
              ShaderMask(
                shaderCallback: (bounds) =>
                    AppColors.primaryGradient.createShader(bounds),
                child: Text(
                  'Welcome to ${AppConstants.appName}',
                  style: AppTextStyles.headlineLarge.copyWith(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'WhatsApp Status Saver',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondaryDark,
                ),
              ),
              const SizedBox(height: 40),

              // Permission Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _storageGranted
                        ? AppColors.success.withValues(alpha: 0.3)
                        : AppColors.glassBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: (_storageGranted ? AppColors.success : AppColors.primary)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.folder_rounded,
                        color: _storageGranted ? AppColors.success : AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Storage Access', style: AppTextStyles.titleMedium.copyWith(
                            color: AppColors.textPrimaryDark,
                          )),
                          const SizedBox(height: 2),
                          Text(
                            'Required to read WhatsApp statuses and save media files',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _storageGranted ? Icons.check_circle_rounded : Icons.circle_outlined,
                      color: _storageGranted ? AppColors.success : AppColors.textTertiaryDark,
                      size: 24,
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 3),

              // Grant Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isRequesting ? null : _requestPermissions,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isRequesting
                      ? const SizedBox(
                          width: 22, height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : Text(
                          _storageGranted ? 'Continue' : 'Grant Permission & Continue',
                          style: AppTextStyles.button.copyWith(color: Colors.white),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _skip,
                child: Text(
                  'Skip for now',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textTertiaryDark),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
