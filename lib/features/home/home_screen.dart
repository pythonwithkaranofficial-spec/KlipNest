import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:klipnest/core/theme/app_colors.dart';
import 'package:klipnest/core/theme/app_text_styles.dart';
import 'package:klipnest/core/constants/app_constants.dart';
import 'package:klipnest/core/utils/file_utils.dart';
import 'providers/home_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ref.read(homeProvider.notifier).loadMedia(),
          child: CustomScrollView(
            slivers: [
              // ── App Bar ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) =>
                                AppColors.primaryGradient.createShader(bounds),
                            child: Text(
                              AppConstants.appName,
                              style: AppTextStyles.headlineLarge.copyWith(color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'WhatsApp Status Saver',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/logo.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 24),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ── Quick Actions ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      // View Statuses
                      Expanded(
                        flex: 2,
                        child: _QuickActionCard(
                          icon: Icons.chat_rounded,
                          title: 'View Statuses',
                          subtitle: 'WhatsApp statuses',
                          gradient: AppColors.primaryGradient,
                          onTap: () => _switchToTab(context, 2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Saved
                      Expanded(
                        child: _QuickActionSmall(
                          icon: Icons.download_done_rounded,
                          label: 'Saved',
                          color: AppColors.success,
                          onTap: () => _switchToTab(context, 1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),

              // ── Recent Saves ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recently Saved', style: AppTextStyles.headlineSmall.copyWith(
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      )),
                      if (homeState.recentCaptures.isNotEmpty)
                        GestureDetector(
                          onTap: () => _switchToTab(context, 1),
                          child: Text('View All', style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.primary,
                          )),
                        ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),

              if (homeState.isLoading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                  ),
                )
              else if (homeState.recentCaptures.isEmpty)
                SliverToBoxAdapter(
                  child: Container(
                    height: 160,
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : AppColors.surfaceVariantLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isDark ? AppColors.glassBorder : const Color(0xFFE0E0EA)),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.download_rounded, size: 40,
                            color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight),
                          const SizedBox(height: 8),
                          Text('No saved statuses yet', style: AppTextStyles.bodyMedium.copyWith(
                            color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                          )),
                          const SizedBox(height: 4),
                          Text('Save statuses from the WhatsApp tab', style: AppTextStyles.caption.copyWith(
                            color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                          )),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 180,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: homeState.recentCaptures.length,
                      itemBuilder: (context, index) {
                        final item = homeState.recentCaptures[index];
                        return GestureDetector(
                          onTap: () => Navigator.of(context).pushNamed('/preview', arguments: item.path),
                          child: Container(
                            width: 130,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: isDark ? AppColors.glassBorder : const Color(0xFFE0E0EA)),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (item.type == MediaType.image)
                                    Image.file(File(item.path), fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => _placeholder(item, isDark))
                                  else
                                    _placeholder(item, isDark),
                                  Positioned.fill(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          stops: const [0.5, 1.0],
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (item.type == MediaType.video)
                                    Positioned(top: 8, right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(6)),
                                        child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
                                      ),
                                    ),
                                  Positioned(left: 8, right: 8, bottom: 8,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.labelSmall.copyWith(color: Colors.white)),
                                        Text(FileUtils.getReadableFileSize(item.size),
                                          style: AppTextStyles.caption.copyWith(color: Colors.white60)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),

              // ── Stats Card ──
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.secondary.withValues(alpha: 0.12),
                        AppColors.primary.withValues(alpha: 0.08),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(color: AppColors.secondary.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      _StatItem(
                        icon: Icons.image_rounded,
                        value: '${homeState.recentCaptures.where((i) => i.type == MediaType.image).length}',
                        label: 'Images',
                        color: AppColors.primary,
                      ),
                      Container(width: 1, height: 40, color: AppColors.glassBorder),
                      _StatItem(
                        icon: Icons.videocam_rounded,
                        value: '${homeState.recentCaptures.where((i) => i.type == MediaType.video).length}',
                        label: 'Videos',
                        color: AppColors.secondary,
                      ),
                      Container(width: 1, height: 40, color: AppColors.glassBorder),
                      _StatItem(
                        icon: Icons.folder_rounded,
                        value: '${homeState.recentCaptures.length}',
                        label: 'Total',
                        color: AppColors.accent,
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder(MediaItem item, bool isDark) {
    return Container(
      color: isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight,
      child: Center(
        child: Icon(
          item.type == MediaType.video ? Icons.videocam_rounded : Icons.image_rounded,
          color: AppColors.primary.withValues(alpha: 0.4), size: 32,
        ),
      ),
    );
  }

  void _switchToTab(BuildContext context, int tabIndex) {
    // Walk up the tree to find _MainShellState which has switchTab
    context.visitAncestorElements((element) {
      final state = element is StatefulElement ? element.state : null;
      if (state != null) {
        try {
          (state as dynamic).switchTab(tabIndex);
          return false; // stop visiting
        } catch (_) {}
      }
      return true; // continue visiting
    });
  }
}

// ─── Home Widgets ─────────────────────────────────────────

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Gradient gradient;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon, required this.title, required this.subtitle,
    required this.gradient, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 90,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: gradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 12, offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, style: AppTextStyles.titleMedium.copyWith(color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTextStyles.caption.copyWith(color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionSmall extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionSmall({
    required this.icon, required this.label, required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(label, style: AppTextStyles.labelSmall.copyWith(
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            )),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatItem({
    required this.icon, required this.value, required this.label, required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.titleLarge.copyWith(color: Colors.white)),
          Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.textSecondaryDark)),
        ],
      ),
    );
  }
}
