import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/banner_repository.dart';
import '../domain/banner_models.dart';

class BannerFeedController extends AsyncNotifier<BannerFeed> {
  @override
  Future<BannerFeed> build() async {
    return ref.read(bannerRepositoryProvider).getCurrentFeed();
  }

  Future<void> refreshFeed() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () =>
          ref.read(bannerRepositoryProvider).getCurrentFeed(forceRefresh: true),
    );
  }
}

final bannerFeedControllerProvider =
    AsyncNotifierProvider<BannerFeedController, BannerFeed>(
      BannerFeedController.new,
    );

final selectedBannerProvider = Provider.family<Banner?, String>((
  ref,
  bannerId,
) {
  final feed = ref.watch(bannerFeedControllerProvider).valueOrNull;
  return feed?.bannerById(bannerId);
});
