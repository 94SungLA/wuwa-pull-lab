import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../../../core/storage/shared_prefs_storage.dart';
import '../domain/banner_models.dart';

abstract class BannerFeedSource {
  Future<BannerFeed> fetchCurrentFeed();
}

class LocalFallbackSource implements BannerFeedSource {
  @override
  Future<BannerFeed> fetchCurrentFeed() async {
    final raw = await rootBundle.loadString(
      'assets/data/fallback_banner_feed.json',
    );
    return BannerFeed.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}

class CacheBannerSource implements BannerFeedSource {
  CacheBannerSource(this.storage);

  final KeyValueStorage storage;

  @override
  Future<BannerFeed> fetchCurrentFeed() async {
    final cached = await storage.loadBannerFeed();
    if (cached == null) {
      throw StateError('No cached banner feed found.');
    }
    final normalized = Map<String, dynamic>.from(cached)
      ..['sourceStatus'] = 'cached';
    return BannerFeed.fromJson(normalized);
  }
}

class OfficialBannerSource implements BannerFeedSource {
  OfficialBannerSource(this.dio);

  final Dio dio;

  @override
  Future<BannerFeed> fetchCurrentFeed() async {
    throw UnimplementedError('Official parser is intentionally conservative.');
  }
}

class CommunityBannerSource implements BannerFeedSource {
  CommunityBannerSource(this.dio, this.fallbackSource);

  final Dio dio;
  final LocalFallbackSource fallbackSource;

  @override
  Future<BannerFeed> fetchCurrentFeed() async {
    final response = await dio.get<String>(
      'https://wutheringwaves.gg/banners/',
      options: Options(responseType: ResponseType.plain),
    );
    final body = response.data ?? '';
    if (body.isEmpty) {
      throw StateError('Community source returned an empty response.');
    }

    final fallback = await fallbackSource.fetchCurrentFeed();
    final period = _extractBannerDates(body);
    return BannerFeed(
      source: 'community_tracker',
      sourceStatus: BannerSourceStatus.live,
      fetchedAt: DateTime.now().toUtc(),
      versionLabel: _extractVersionLabel(body) ?? fallback.versionLabel,
      banners: fallback.banners
          .map(
            (banner) => Banner(
              bannerId: banner.bannerId,
              bannerType: banner.bannerType,
              name: banner.name,
              startAt: period?.$1 ?? banner.startAt,
              endAt: period?.$2 ?? banner.endAt,
              featuredFiveStars: banner.featuredFiveStars,
              featuredFourStars: banner.featuredFourStars,
              pityRules: banner.pityRules,
              media: banner.media,
            ),
          )
          .toList(),
    );
  }

  (DateTime, DateTime)? _extractBannerDates(String body) {
    final regex = RegExp(
      r'(\d{4}-\d{2}-\d{2}).*?(\d{4}-\d{2}-\d{2})',
      dotAll: true,
    );
    final match = regex.firstMatch(body);
    if (match == null) {
      return null;
    }
    final start = DateTime.tryParse(match.group(1)!);
    final end = DateTime.tryParse(match.group(2)!);
    if (start == null || end == null) {
      return null;
    }
    return (start, end);
  }

  String? _extractVersionLabel(String body) {
    final regex = RegExp(r'(\d+\.\d+\s*Phase\s*\d+)');
    return regex.firstMatch(body)?.group(1);
  }
}
