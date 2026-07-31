import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Permission utility helpers for KlipNest
class PermissionUtils {
  PermissionUtils._();

  /// Request media access permissions (Android 13+ aware)
  static Future<bool> requestMediaPermissions() async {
    if (Platform.isAndroid) {
      // Android 13+ uses granular media permissions
      final results = await [
        Permission.videos,
        Permission.photos,
      ].request();

      // Fallback for older Android versions
      if (results.values.any((s) => s.isPermanentlyDenied)) {
        final storageResult = await Permission.storage.request();
        return storageResult.isGranted;
      }

      return results.values.every(
        (status) => status.isGranted || status.isLimited,
      );
    }
    return true;
  }

  /// Check if media permissions are granted
  static Future<bool> hasMediaPermission() async {
    if (Platform.isAndroid) {
      final v = await Permission.videos.isGranted;
      final p = await Permission.photos.isGranted;
      if (v && p) return true;
      return await Permission.storage.isGranted;
    }
    return true;
  }

  /// Open app settings when permission is permanently denied
  static Future<void> openSettings() async {
    await openAppSettings();
  }

  /// Show a dialog explaining why a permission is needed
  static Future<bool> showPermissionRationale(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Allow'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
