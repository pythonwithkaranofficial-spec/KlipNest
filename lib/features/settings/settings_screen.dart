import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:klipnest/core/theme/app_colors.dart';
import 'package:klipnest/core/theme/app_text_styles.dart';
import 'providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 100),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Settings', style: AppTextStyles.headlineLarge.copyWith(
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              )),
            ),
            const SizedBox(height: 24),

            // Status Settings
            _SectionHeader(title: 'Status Saver'),
            _SettingsToggle(
              icon: Icons.auto_fix_high_rounded,
              iconColor: AppColors.primary,
              title: 'Auto Refresh',
              subtitle: 'Automatically refresh status list',
              value: settings.autoClean,
              isDark: isDark,
              onChanged: (v) => notifier.setAutoClean(v),
            ),
            const SizedBox(height: 16),

            // Storage
            _SectionHeader(title: 'Storage'),
            _SettingsTile(
              icon: Icons.folder_rounded,
              iconColor: AppColors.secondary,
              title: 'Save Location',
              subtitle: 'DCIM/KlipNest/WhatsApp/',
              isDark: isDark,
              onTap: () => _showInfo(context, 'Statuses are saved to DCIM/KlipNest/WhatsApp/'),
            ),
            _SettingsTile(
              icon: Icons.delete_sweep_rounded,
              iconColor: AppColors.error,
              title: 'Auto Delete',
              subtitle: settings.autoDeleteDays == 0
                  ? 'Off'
                  : 'After ${settings.autoDeleteDays} days',
              isDark: isDark,
              onTap: () => _showAutoDeletePicker(context, notifier, settings.autoDeleteDays),
            ),
            const SizedBox(height: 16),

            // Appearance
            _SectionHeader(title: 'Appearance'),
            _SettingsTile(
              icon: Icons.palette_rounded,
              iconColor: AppColors.primary,
              title: 'Theme',
              subtitle: _themeModeLabel(settings.themeMode),
              isDark: isDark,
              onTap: () => _showThemePicker(context, notifier, settings.themeMode),
            ),
            const SizedBox(height: 16),

            // Permissions
            _SectionHeader(title: 'Permissions'),
            _SettingsTile(
              icon: Icons.security_rounded,
              iconColor: AppColors.info,
              title: 'Storage Access',
              subtitle: 'Manage media permissions',
              isDark: isDark,
              onTap: () => _openAppSettings(context),
            ),
            const SizedBox(height: 16),

            // About
            _SectionHeader(title: 'About'),
            _SettingsTile(
              icon: Icons.info_outline_rounded,
              iconColor: AppColors.textSecondaryDark,
              title: 'KlipNest',
              subtitle: 'v1.0.0 • by Karan Saini',
              isDark: isDark,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  String _themeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark: return 'Dark';
      case ThemeMode.light: return 'Light';
      case ThemeMode.system: return 'System';
    }
  }

  void _showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _openAppSettings(BuildContext context) async {
    final opened = await openAppSettings();
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open app settings')),
      );
    }
  }

  void _showAutoDeletePicker(BuildContext context, SettingsNotifier notifier, int current) {
    final options = {'Off': 0, '7 days': 7, '30 days': 30, '90 days': 90};
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Auto Delete', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 16),
            ...options.entries.map((e) => ListTile(
              title: Text(e.key),
              trailing: current == e.value ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
              onTap: () { notifier.setAutoDeleteDays(e.value); Navigator.pop(ctx); },
            )),
          ],
        ),
      ),
    );
  }

  void _showThemePicker(BuildContext context, SettingsNotifier notifier, ThemeMode current) {
    final options = {'System': ThemeMode.system, 'Dark': ThemeMode.dark, 'Light': ThemeMode.light};
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Theme', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 16),
            ...options.entries.map((e) => ListTile(
              title: Text(e.key),
              trailing: current == e.value ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
              onTap: () { notifier.setThemeMode(e.value); Navigator.pop(ctx); },
            )),
          ],
        ),
      ),
    );
  }
}

// ─── Setting Widgets ────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Text(title, style: AppTextStyles.labelLarge.copyWith(color: AppColors.primary)),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool isDark;
  final VoidCallback onTap;
  const _SettingsTile({required this.icon, required this.iconColor, required this.title, required this.subtitle, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(title, style: AppTextStyles.titleMedium.copyWith(
        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
      )),
      subtitle: Text(subtitle, style: AppTextStyles.bodySmall.copyWith(
        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
      )),
      trailing: Icon(Icons.chevron_right_rounded, color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight),
      onTap: onTap,
    );
  }
}

class _SettingsToggle extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final bool isDark;
  final ValueChanged<bool> onChanged;
  const _SettingsToggle({required this.icon, required this.iconColor, required this.title, required this.subtitle, required this.value, required this.isDark, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(title, style: AppTextStyles.titleMedium.copyWith(
        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
      )),
      subtitle: Text(subtitle, style: AppTextStyles.bodySmall.copyWith(
        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
      )),
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }
}
