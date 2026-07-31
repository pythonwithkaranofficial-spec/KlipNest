/// KlipNest – Application Constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'KlipNest';
  static const String appTagline = 'WhatsApp Status Saver';
  static const String developer = 'Karan Saini';

  // Storage Paths
  static const String baseFolderName = 'KlipNest';
  static const String whatsappFolder = 'WhatsApp';

  // WhatsApp Status Paths
  static const String whatsappStatusPath =
      '/storage/emulated/0/Android/media/com.whatsapp/WhatsApp/Media/.Statuses';
  static const String whatsappLegacyPath =
      '/storage/emulated/0/WhatsApp/Media/.Statuses';
  static const String whatsappBusinessPath =
      '/storage/emulated/0/Android/media/com.whatsapp.w4b/WhatsApp Business/Media/.Statuses';


  // Shared Preferences Keys
  static const String prefAutoClean = 'auto_clean';
  static const String prefAutoDelete = 'auto_delete_days';
  static const String prefThemeMode = 'theme_mode';

  // Animation Durations
  static const Duration splashDuration = Duration(milliseconds: 2000);
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animMedium = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);
}
