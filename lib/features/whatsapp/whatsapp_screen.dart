import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import 'package:klipnest/core/theme/app_colors.dart';
import 'package:klipnest/core/theme/app_text_styles.dart';
import 'package:klipnest/core/utils/file_utils.dart';
import 'package:klipnest/core/constants/app_constants.dart';

class WhatsAppScreen extends StatefulWidget {
  const WhatsAppScreen({super.key});

  @override
  State<WhatsAppScreen> createState() => _WhatsAppScreenState();
}

class _WhatsAppScreenState extends State<WhatsAppScreen>
    with SingleTickerProviderStateMixin {
  List<File> _images = [];
  List<File> _videos = [];
  bool _isLoading = true;
  bool _permissionDenied = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadStatuses();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStatuses() async {
    setState(() { _isLoading = true; _permissionDenied = false; });

    final hasPermission = await _checkPermission();
    if (!hasPermission) {
      setState(() { _isLoading = false; _permissionDenied = true; });
      return;
    }

    try {
      final paths = [
        AppConstants.whatsappStatusPath,
        AppConstants.whatsappLegacyPath,
        AppConstants.whatsappBusinessPath,
      ];

      final List<File> images = [];
      final List<File> videos = [];

      for (final path in paths) {
        final dir = Directory(path);
        if (await dir.exists()) {
          try {
            await for (final entity in dir.list()) {
              if (entity is File) {
                final name = entity.path.split('/').last;
                if (name.startsWith('.')) continue;
                final ext = name.split('.').last.toLowerCase();
                if (['jpg', 'jpeg', 'png', 'gif'].contains(ext)) {
                  images.add(entity);
                } else if (ext == 'mp4') {
                  videos.add(entity);
                }
              }
            }
          } catch (_) {}
        }
      }

      // Sort newest first
      images.sort((a, b) {
        try { return b.statSync().modified.compareTo(a.statSync().modified); }
        catch (_) { return 0; }
      });
      videos.sort((a, b) {
        try { return b.statSync().modified.compareTo(a.statSync().modified); }
        catch (_) { return 0; }
      });

      if (mounted) {
        setState(() { _images = images; _videos = videos; _isLoading = false; });
      }
    } catch (e) {
      if (mounted) {
        setState(() { _isLoading = false; _images = []; _videos = []; });
      }
    }
  }

  Future<bool> _checkPermission() async {
    if (Platform.isAndroid) {
      if (await Permission.manageExternalStorage.isGranted) return true;
      return await Permission.storage.isGranted;
    }
    return true;
  }

  Future<void> _requestPermission() async {
    final status = await Permission.manageExternalStorage.request();
    if (!status.isGranted) {
      await Permission.storage.request();
    }
    await _loadStatuses();
  }

  Future<void> _saveStatus(File file) async {
    try {
      final destDir = await FileUtils.getWhatsAppDirectory();
      final name = file.path.split('/').last;
      final destPath = '${destDir.path}/$name';
      final destFile = File(destPath);

      if (await destFile.exists()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Status already saved')),
          );
        }
        return;
      }

      await file.copy(destPath);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status saved successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    }
  }

  Future<void> _shareStatus(File file) async {
    await Share.shareXFiles([XFile(file.path)]);
  }

  void _previewStatus(File file) {
    Navigator.of(context).pushNamed('/preview', arguments: file.path);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalCount = _images.length + _videos.length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('WhatsApp Status', style: AppTextStyles.headlineLarge.copyWith(
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      )),
                      const SizedBox(height: 4),
                      Text('$totalCount statuses found', style: AppTextStyles.bodySmall.copyWith(
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      )),
                    ],
                  ),
                  IconButton(
                    onPressed: _loadStatuses,
                    icon: Icon(Icons.refresh_rounded, color: AppColors.secondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Category Tabs
            if (!_isLoading && !_permissionDenied && totalCount > 0)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                height: 42,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surfaceVariantLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.primary,
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: Colors.white,
                  unselectedLabelColor: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  labelStyle: AppTextStyles.labelMedium,
                  tabs: [
                    Tab(text: '📸 Images (${_images.length})'),
                    Tab(text: '🎥 Videos (${_videos.length})'),
                  ],
                ),
              ),
            const SizedBox(height: 12),

            // Content
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.secondary))
                  : _permissionDenied
                      ? _buildPermissionDenied(isDark)
                      : totalCount == 0
                          ? _buildEmpty(isDark)
                          : TabBarView(
                              controller: _tabController,
                              children: [
                                _buildGrid(_images, false, isDark),
                                _buildGrid(_videos, true, isDark),
                              ],
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionDenied(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.warning.withValues(alpha: 0.15),
              ),
              child: const Icon(Icons.lock_rounded, color: AppColors.warning, size: 36),
            ),
            const SizedBox(height: 20),
            Text('Permission Required', style: AppTextStyles.headlineMedium.copyWith(
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            )),
            const SizedBox(height: 12),
            Text(
              'Please allow storage permission to view statuses.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _requestPermission,
                icon: const Icon(Icons.shield_rounded),
                label: const Text('Grant Permission'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline_rounded, size: 56,
              color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight),
            const SizedBox(height: 16),
            Text('No statuses available', style: AppTextStyles.headlineSmall.copyWith(
              color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
            )),
            const SizedBox(height: 8),
            Text('View some in WhatsApp first.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
              )),
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: _loadStatuses,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(List<File> files, bool isVideoTab, bool isDark) {
    if (files.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isVideoTab ? Icons.videocam_off_rounded : Icons.image_not_supported_rounded,
              size: 48,
              color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
            ),
            const SizedBox(height: 12),
            Text(
              isVideoTab ? 'No video statuses' : 'No image statuses',
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: files.length,
      itemBuilder: (context, index) {
        final file = files[index];
        return GestureDetector(
          onTap: () => _previewStatus(file),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceVariantLight,
              border: Border.all(color: isDark ? AppColors.glassBorder : const Color(0xFFE0E0EA)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Column(
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (isVideoTab)
                          _VideoThumbnail(file: file)
                        else
                          Image.file(file, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _thumbPlaceholder(isVideoTab)),
                        if (isVideoTab)
                          Center(
                            child: Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.black.withValues(alpha: 0.5),
                              ),
                              child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _ActionIcon(
                          icon: Icons.visibility_rounded,
                          color: AppColors.primary,
                          onTap: () => _previewStatus(file),
                        ),
                        _ActionIcon(
                          icon: Icons.download_rounded,
                          color: AppColors.success,
                          onTap: () => _saveStatus(file),
                        ),
                        _ActionIcon(
                          icon: Icons.share_rounded,
                          color: AppColors.secondary,
                          onTap: () => _shareStatus(file),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _thumbPlaceholder(bool isVideo) {
    return Container(
      color: AppColors.surfaceVariantDark,
      child: Center(
        child: Icon(
          isVideo ? Icons.videocam_rounded : Icons.image_rounded,
          color: AppColors.secondary.withValues(alpha: 0.4),
          size: 32,
        ),
      ),
    );
  }
}

/// Generates a real video thumbnail by initializing a VideoPlayerController
/// and grabbing the first frame.
class _VideoThumbnail extends StatefulWidget {
  final File file;
  const _VideoThumbnail({required this.file});

  @override
  State<_VideoThumbnail> createState() => _VideoThumbnailState();
}

class _VideoThumbnailState extends State<_VideoThumbnail> {
  VideoPlayerController? _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initThumbnail();
  }

  Future<void> _initThumbnail() async {
    try {
      _controller = VideoPlayerController.file(widget.file);
      await _controller!.initialize();
      // Seek slightly past start to get a real frame
      await _controller!.seekTo(const Duration(milliseconds: 100));
      if (mounted) setState(() => _initialized = true);
    } catch (_) {
      // If video can't be read, just show placeholder
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_initialized && _controller != null) {
      return FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: _controller!.value.size.width,
          height: _controller!.value.size.height,
          child: VideoPlayer(_controller!),
        ),
      );
    }
    return Container(
      color: AppColors.surfaceVariantDark,
      child: Center(
        child: Icon(Icons.videocam_rounded,
          color: AppColors.secondary.withValues(alpha: 0.4), size: 32),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionIcon({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: color.withValues(alpha: 0.12),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}
