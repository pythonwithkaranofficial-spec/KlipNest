import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:klipnest/core/utils/file_utils.dart';

// ─── Media Item Model ───────────────────────────────────────

class MediaItem {
  final String path;
  final String name;
  final MediaType type;
  final DateTime modified;
  final int size;

  const MediaItem({
    required this.path,
    required this.name,
    required this.type,
    required this.modified,
    required this.size,
  });
}

// ─── Home State ─────────────────────────────────────────────

class HomeState {
  final List<MediaItem> recentCaptures; // saved statuses
  final bool isLoading;
  final String? error;

  const HomeState({
    this.recentCaptures = const [],
    this.isLoading = true,
    this.error,
  });

  HomeState copyWith({
    List<MediaItem>? recentCaptures,
    bool? isLoading,
    String? error,
  }) {
    return HomeState(
      recentCaptures: recentCaptures ?? this.recentCaptures,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// ─── Home Notifier ──────────────────────────────────────────

class HomeNotifier extends StateNotifier<HomeState> {
  HomeNotifier() : super(const HomeState()) {
    loadMedia();
  }

  Future<void> loadMedia() async {
    state = state.copyWith(isLoading: true);
    try {
      final dir = await FileUtils.getWhatsAppDirectory();
      final items = await _loadFromDirectory(dir);
      items.sort((a, b) => b.modified.compareTo(a.modified));
      state = state.copyWith(
        recentCaptures: items,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<List<MediaItem>> _loadFromDirectory(Directory dir) async {
    final items = <MediaItem>[];
    if (!await dir.exists()) return items;

    await for (final entity in dir.list()) {
      if (entity is File) {
        final type = FileUtils.getMediaType(entity.path);
        if (type != MediaType.unknown) {
          final stat = await entity.stat();
          items.add(MediaItem(
            path: entity.path,
            name: entity.path.split('/').last,
            type: type,
            modified: stat.modified,
            size: stat.size,
          ));
        }
      }
    }
    return items;
  }

  Future<void> deleteItem(MediaItem item) async {
    final file = File(item.path);
    if (await file.exists()) {
      await file.delete();
    }
    await loadMedia();
  }
}

// ─── Providers ──────────────────────────────────────────────

final homeProvider =
    StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier();
});
