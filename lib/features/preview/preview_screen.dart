import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:klipnest/core/theme/app_colors.dart';
import 'package:klipnest/core/theme/app_text_styles.dart';
import 'package:klipnest/core/utils/file_utils.dart';

class PreviewScreen extends StatefulWidget {
  final String filePath;
  const PreviewScreen({super.key, required this.filePath});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  late MediaType _mediaType;
  bool _isSaving = false;

  // Video
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _videoReady = false;
  String? _videoError;

  @override
  void initState() {
    super.initState();
    _mediaType = FileUtils.getMediaType(widget.filePath);
    if (_mediaType == MediaType.video) {
      _initVideo();
    }
  }

  Future<void> _initVideo() async {
    try {
      _videoController = VideoPlayerController.file(File(widget.filePath));
      await _videoController!.initialize();
      _chewieController = ChewieController(
        videoPlayerController: _videoController!,
        autoPlay: true,
        looping: false,
        showControls: true,
        allowFullScreen: false,
        materialProgressColors: ChewieProgressColors(
          playedColor: AppColors.primary,
          handleColor: AppColors.primary,
          backgroundColor: AppColors.surfaceVariantDark,
          bufferedColor: AppColors.primary.withValues(alpha: 0.3),
        ),
      );
      if (mounted) setState(() => _videoReady = true);
    } catch (e) {
      if (mounted) setState(() => _videoError = e.toString());
    }
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _mediaType == MediaType.video ? 'Video Preview' : 'Image Preview',
          style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          // Preview area
          Expanded(
            child: Center(
              child: _mediaType == MediaType.image
                ? InteractiveViewer(
                    child: Image.file(
                      File(widget.filePath),
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => _errorWidget(),
                    ),
                  )
                : _buildVideoPlayer(),
            ),
          ),

          // Action Bar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                // File info
                Row(
                  children: [
                    Icon(
                      _mediaType == MediaType.video ? Icons.videocam_rounded : Icons.image_rounded,
                      color: AppColors.primary, size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.filePath.split('/').last,
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondaryDark),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Primary actions
                Row(
                  children: [
                    _ActionButton(
                      icon: Icons.save_rounded,
                      label: 'Save',
                      color: AppColors.success,
                      isLoading: _isSaving,
                      onTap: () => _saveFile(context),
                    ),
                    const SizedBox(width: 12),
                    _ActionButton(
                      icon: Icons.share_rounded,
                      label: 'Share',
                      color: AppColors.secondary,
                      onTap: () => _shareFile(),
                    ),
                    const SizedBox(width: 12),
                    _ActionButton(
                      icon: Icons.repeat_rounded,
                      label: 'Repost',
                      color: AppColors.primary,
                      onTap: () => _repostToWhatsApp(),
                    ),
                    const SizedBox(width: 12),
                    _ActionButton(
                      icon: Icons.delete_outline_rounded,
                      label: 'Delete',
                      color: AppColors.error,
                      onTap: () => _deleteFile(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (_videoError != null) {
      return _errorWidget();
    }
    if (!_videoReady) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16),
          Text('Loading video...', style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondaryDark,
          )),
        ],
      );
    }
    return AspectRatio(
      aspectRatio: _videoController!.value.aspectRatio,
      child: Chewie(controller: _chewieController!),
    );
  }

  Widget _errorWidget() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.broken_image_rounded, color: AppColors.error, size: 48),
        const SizedBox(height: 12),
        Text('Failed to load media', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondaryDark)),
      ],
    );
  }

  Future<void> _saveFile(BuildContext context) async {
    setState(() => _isSaving = true);
    try {
      final destDir = await FileUtils.getWhatsAppDirectory();
      final fileName = widget.filePath.split('/').last;
      final destPath = '${destDir.path}/$fileName';
      final destFile = File(destPath);

      if (await destFile.exists()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Status already saved')),
          );
        }
      } else {
        await File(widget.filePath).copy(destPath);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Status saved successfully')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _shareFile() async {
    await Share.shareXFiles([XFile(widget.filePath)]);
  }

  Future<void> _repostToWhatsApp() async {
    await Share.shareXFiles([XFile(widget.filePath)], text: '');
  }

  Future<void> _deleteFile(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        title: Text('Delete', style: AppTextStyles.headlineMedium.copyWith(color: Colors.white)),
        content: Text('Delete this file permanently?', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondaryDark)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: AppColors.textSecondaryDark))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await File(widget.filePath).delete();
      if (mounted) Navigator.pop(context);
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isLoading;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: isLoading ? null : onTap,
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: color.withValues(alpha: 0.12),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: color, strokeWidth: 2))
              else
                Icon(icon, color: color, size: 20),
              const SizedBox(height: 2),
              Text(label, style: AppTextStyles.labelSmall.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
