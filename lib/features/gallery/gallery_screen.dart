import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:klipnest/core/theme/app_colors.dart';
import 'package:klipnest/core/theme/app_text_styles.dart';
import 'package:klipnest/core/utils/file_utils.dart';
import 'package:klipnest/features/home/providers/home_provider.dart';

final galleryTabProvider = StateProvider<int>((ref) => 0);

class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);
    final currentTab = ref.watch(galleryTabProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabs = ['All', 'Images', 'Videos'];

    final allItems = homeState.recentCaptures;
    List<MediaItem> filteredItems;
    switch (currentTab) {
      case 1:
        filteredItems = allItems.where((i) => i.type == MediaType.image).toList();
        break;
      case 2:
        filteredItems = allItems.where((i) => i.type == MediaType.video).toList();
        break;
      default:
        filteredItems = allItems;
    }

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
                  Text('Saved Statuses', style: AppTextStyles.headlineLarge.copyWith(
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  )),
                  IconButton(
                    onPressed: () => ref.read(homeProvider.notifier).loadMedia(),
                    icon: Icon(Icons.refresh_rounded, color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('${filteredItems.length} items', style: AppTextStyles.bodySmall.copyWith(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              )),
            ),
            const SizedBox(height: 16),
            // Category Tabs
            SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: tabs.length,
                itemBuilder: (context, index) {
                  final isSelected = currentTab == index;
                  return GestureDetector(
                    onTap: () => ref.read(galleryTabProvider.notifier).state = index,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: isSelected ? AppColors.primary : (isDark ? AppColors.surfaceDark : AppColors.surfaceVariantLight),
                        border: isSelected ? null : Border.all(
                          color: isDark ? AppColors.glassBorder : const Color(0xFFE0E0EA),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(tabs[index], style: AppTextStyles.labelMedium.copyWith(
                        color: isSelected ? Colors.white : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                      )),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            // Grid
            Expanded(
              child: homeState.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : filteredItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.download_rounded, size: 56,
                            color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight),
                          const SizedBox(height: 12),
                          Text('No saved statuses', style: AppTextStyles.bodyLarge.copyWith(
                            color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                          )),
                          const SizedBox(height: 8),
                          Text('Statuses you save will appear here',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                            )),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
                        return GestureDetector(
                          onTap: () => Navigator.of(context).pushNamed('/preview', arguments: item.path),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (item.type == MediaType.image)
                                    Image.file(File(item.path), fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => _placeholder(item))
                                  else
                                    _placeholder(item),
                                  if (item.type == MediaType.video)
                                    const Center(child: Icon(Icons.play_circle_filled, color: Colors.white70, size: 32)),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(MediaItem item) {
    return Container(
      color: AppColors.surfaceVariantDark,
      child: Center(
        child: Icon(
          item.type == MediaType.video ? Icons.videocam_rounded : Icons.image_rounded,
          color: AppColors.primary.withValues(alpha: 0.4), size: 28,
        ),
      ),
    );
  }
}
