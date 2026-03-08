import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_prefs_storage.dart';
import '../domain/banner_models.dart';
import 'banner_sources.dart';

abstract class BannerRepository {
  Future<BannerFeed> getCurrentFeed({bool forceRefresh = false});
}

class BannerRepositoryImpl implements BannerRepository {
  BannerRepositoryImpl({
    required this.officialSource,
    required this.communitySource,
    required this.cacheSource,
    required this.fallbackSource,
    required this.storage,
  });

  final BannerFeedSource officialSource;
  final BannerFeedSource communitySource;
  final BannerFeedSource cacheSource;
  final BannerFeedSource fallbackSource;
  final KeyValueStorage storage;

  @override
  Future<BannerFeed> getCurrentFeed({bool forceRefresh = false}) async {
    final sources = [
      if (forceRefresh) ...[
        officialSource,
        communitySource,
      ] else ...[
        officialSource,
        communitySource,
        cacheSource,
      ],
      fallbackSource,
    ];

    for (final source in sources) {
      try {
        final feed = await source.fetchCurrentFeed();
        if (feed.sourceStatus == BannerSourceStatus.live) {
          await storage.saveBannerFeed(feed.toJson());
        }
        return feed;
      } catch (_) {
        continue;
      }
    }
    throw StateError('Unable to resolve any banner feed source.');
  }
}

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 8),
      sendTimeout: const Duration(seconds: 5),
    ),
  );
});

final keyValueStorageProvider = Provider<KeyValueStorage>(
  (ref) => KeyValueStorage(),
);

final localFallbackSourceProvider = Provider<LocalFallbackSource>(
  (ref) => LocalFallbackSource(),
);

final cacheBannerSourceProvider = Provider<CacheBannerSource>((ref) {
  return CacheBannerSource(ref.watch(keyValueStorageProvider));
});

final officialBannerSourceProvider = Provider<OfficialBannerSource>((ref) {
  return OfficialBannerSource(ref.watch(dioProvider));
});

final communityBannerSourceProvider = Provider<CommunityBannerSource>((ref) {
  return CommunityBannerSource(
    ref.watch(dioProvider),
    ref.watch(localFallbackSourceProvider),
  );
});

final bannerRepositoryProvider = Provider<BannerRepository>((ref) {
  return BannerRepositoryImpl(
    officialSource: ref.watch(officialBannerSourceProvider),
    communitySource: ref.watch(communityBannerSourceProvider),
    cacheSource: ref.watch(cacheBannerSourceProvider),
    fallbackSource: ref.watch(localFallbackSourceProvider),
    storage: ref.watch(keyValueStorageProvider),
  );
});
