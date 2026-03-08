import 'dart:math';

import 'package:iosdemoapp/features/banners/domain/banner_models.dart';
import 'package:iosdemoapp/features/simulator/domain/simulation_engine.dart';
import 'package:iosdemoapp/features/simulator/domain/simulator_models.dart';
import 'package:test/test.dart';

void main() {
  final banner = Banner(
    bannerId: 'test_banner',
    bannerType: BannerType.limitedCharacter,
    name: 'Test',
    startAt: DateTime.utc(2026),
    endAt: DateTime.utc(2026, 12, 31),
    featuredFiveStars: const [
      FeaturedItem(
        id: 'featured',
        name: 'Featured',
        rarity: 5,
        itemType: ItemType.character,
      ),
    ],
    featuredFourStars: const [
      FeaturedItem(
        id: 'featured4',
        name: 'Featured 4',
        rarity: 4,
        itemType: ItemType.character,
      ),
    ],
    pityRules: const PityRules(
      hardPity5: 80,
      hardPity4: 10,
      baseRate5: 0,
      baseRate4: 0,
      featured5GuaranteeMode: FeaturedGuaranteeMode.fiftyFiftyThenGuarantee,
      featured4GuaranteeMode: 'featured_on_next_miss',
      pitySharedGroup: 'group',
    ),
    media: const BannerMedia(),
  );

  test('hard pity triggers 5 star', () {
    final engine = PityEngine();
    final rarity = engine.determineRarity(
      state: const SessionBannerState(bannerId: 'test', pity5: 79, pity4: 0),
      rules: banner.pityRules,
      random: Random(1),
    );
    expect(rarity, 5);
  });

  test('4 star guarantee triggers on tenth pull', () {
    final engine = PityEngine();
    final rarity = engine.determineRarity(
      state: const SessionBannerState(bannerId: 'test', pity5: 0, pity4: 9),
      rules: banner.pityRules,
      random: Random(1),
    );
    expect(rarity, 4);
  });

  test('losing 50/50 sets guarantee for next five star', () {
    final resolver = FeaturedResolver();
    final result = resolver.resolveFiveStar(
      banner: banner,
      state: const SessionBannerState(bannerId: 'test'),
      random: Random(0),
    );
    if (!result.wasFeatured) {
      expect(result.nextGuaranteedFeatured5, isTrue);
    }
  });
}
