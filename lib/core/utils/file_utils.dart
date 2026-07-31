import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../constants/app_constants.dart';

/// File utility helpers for KlipNest storage operations
class FileUtils {
  FileUtils._();

  /// Get or create the base KlipNest directory in DCIM
  static Future<Directory> getBaseDirectory() async {
    final dcim = Directory('/storage/emulated/0/DCIM/${AppConstants.baseFolderName}');
    if (!await dcim.exists()) {
      await dcim.create(recursive: true);
    }
    return dcim;
  }

  /// Get or create the WhatsApp saves directory
  static Future<Directory> getWhatsAppDirectory() async {
    final base = await getBaseDirectory();
    final sub = Directory('${base.path}/${AppConstants.whatsappFolder}');
    if (!await sub.exists()) {
      await sub.create(recursive: true);
    }
    return sub;
  }

  /// Get the app's temporary directory for processing
  static Future<Directory> getTempProcessingDir() async {
    final temp = await getTemporaryDirectory();
    final processingDir = Directory('${temp.path}/klipnest_processing');
    if (!await processingDir.exists()) {
      await processingDir.create(recursive: true);
    }
    return processingDir;
  }

  /// Get file size in a human-readable format
  static String getReadableFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// Get media type from file extension
  static MediaType getMediaType(String path) {
    final ext = path.split('.').last.toLowerCase();
    switch (ext) {
      case 'mp4':
      case 'mkv':
      case 'avi':
      case 'mov':
      case 'webm':
        return MediaType.video;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'webp':
      case 'gif':
        return MediaType.image;
      default:
        return MediaType.unknown;
    }
  }
}

enum MediaType { video, image, unknown }
