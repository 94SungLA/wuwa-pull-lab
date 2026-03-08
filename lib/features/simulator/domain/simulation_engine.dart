import 'dart:math';

import '../../banners/domain/banner_models.dart';
import 'simulator_models.dart';

const _featuredFourStarRateUpChance = 0.5;
const _baseFiveStarRate = 0.008;

// Community-estimated soft pity curve based on large pull samples, not
// officially published odds beyond the base rate and hard pity.
double _communityCalibratedFiveStarRate(int nextPity5) {
  if (nextPity5 <= 65) {
    return _baseFiveStarRate;
  }
  if (nextPity5 <= 70) {
    return 0.008 + (nextPity5 - 65) * 0.04;
  }
  if (nextPity5 <= 75) {
    return 0.208 + (nextPity5 - 70) * 0.08;
  }
  if (nextPity5 <= 78) {
    return 0.608 + (nextPity5 - 75) * 0.10;
  }
  if (nextPity5 >= 79) {
    return 1.0;
  }
  return _baseFiveStarRate;
}

class PityEngine {
  int determineRarity({
    required SessionBannerState state,
    required PityRules rules,
    required Random random,
  }) {
    final nextPity5 = state.pity5 + 1;
    final nextPity4 = state.pity4 + 1;

    if (nextPity5 >= rules.hardPity5) {
      return 5;
    }

    final roll = random.nextDouble();
    final calibratedFiveStarRate = _communityCalibratedFiveStarRate(nextPity5);
    if (roll < calibratedFiveStarRate) {
      return 5;
    }

    if (nextPity4 >= rules.hardPity4) {
      return 4;
    }

    if (roll < calibratedFiveStarRate + rules.baseRate4) {
      return 4;
    }
    return 3;
  }
}

class FeaturedResolver {
  FeaturedResolution resolveFiveStar({
    required Banner banner,
    required SessionBannerState state,
    required Random random,
  }) {
    final guaranteed = state.guaranteedFeatured5;
    final mode = banner.pityRules.featured5GuaranteeMode;

    if (mode == FeaturedGuaranteeMode.alwaysFeatured) {
      return FeaturedResolution(
        wasFeatured: true,
        wasGuaranteed: true,
        itemName: banner.featuredFiveStars.first.resolvedName,
        itemType: banner.featuredFiveStars.first.itemType,
        nextGuaranteedFeatured5: false,
      );
    }

    if (mode == FeaturedGuaranteeMode.fiftyFiftyThenGuarantee) {
      final featured = guaranteed || random.nextBool();
      return FeaturedResolution(
        wasFeatured: featured,
        wasGuaranteed: guaranteed,
        itemName: featured
            ? banner.featuredFiveStars.first.resolvedName
            : '常駐 5★ ${banner.bannerType == BannerType.limitedWeapon ? '武器' : '角色'}',
        itemType: banner.bannerType == BannerType.limitedWeapon
            ? ItemType.weapon
            : ItemType.character,
        nextGuaranteedFeatured5: !featured,
      );
    }

    return FeaturedResolution(
      wasFeatured: false,
      wasGuaranteed: false,
      itemName: '常駐 5★',
      itemType: banner.bannerType == BannerType.limitedWeapon
          ? ItemType.weapon
          : ItemType.character,
      nextGuaranteedFeatured5: false,
    );
  }

  FeaturedResolution resolveFourStar({
    required Banner banner,
    required SessionBannerState state,
    required Random random,
  }) {
    if (banner.featuredFourStars.isEmpty) {
      final itemType = _randomOffBannerFourStarType(random);
      return FeaturedResolution(
        wasFeatured: false,
        wasGuaranteed: false,
        itemName: '常駐 4★ ${itemType == ItemType.weapon ? '武器' : '角色'}',
        itemType: itemType,
        nextGuaranteedFeatured4: false,
      );
    }

    final guaranteed = state.guaranteedFeatured4;
    final featured =
        guaranteed || random.nextDouble() < _featuredFourStarRateUpChance;
    final featuredItem = banner
        .featuredFourStars[random.nextInt(banner.featuredFourStars.length)];
    final offBannerItemType = _randomOffBannerFourStarType(random);

    return FeaturedResolution(
      wasFeatured: featured,
      wasGuaranteed: guaranteed,
      itemName: featured
          ? featuredItem.resolvedName
          : '常駐 4★ ${offBannerItemType == ItemType.weapon ? '武器' : '角色'}',
      itemType: featured ? featuredItem.itemType : offBannerItemType,
      nextGuaranteedFeatured4: !featured,
    );
  }

  ItemType _randomOffBannerFourStarType(Random random) {
    return random.nextBool() ? ItemType.character : ItemType.weapon;
  }
}

class FeaturedResolution {
  const FeaturedResolution({
    required this.wasFeatured,
    required this.wasGuaranteed,
    required this.itemName,
    required this.itemType,
    this.nextGuaranteedFeatured5 = false,
    this.nextGuaranteedFeatured4 = false,
  });

  final bool wasFeatured;
  final bool wasGuaranteed;
  final String itemName;
  final ItemType itemType;
  final bool nextGuaranteedFeatured5;
  final bool nextGuaranteedFeatured4;
}

class PullExecutor {
  PullExecutor({PityEngine? pityEngine, FeaturedResolver? featuredResolver})
    : pityEngine = pityEngine ?? PityEngine(),
      featuredResolver = featuredResolver ?? FeaturedResolver();

  final PityEngine pityEngine;
  final FeaturedResolver featuredResolver;

  PullBatchResult runSinglePull(
    Banner banner,
    SessionBannerState state, {
    Random? random,
  }) {
    final randomizer = random ?? Random();
    final rarity = pityEngine.determineRarity(
      state: state,
      rules: banner.pityRules,
      random: randomizer,
    );
    final pityBefore = state.pity5;

    late PullResult result;
    var nextState = state.copyWith(totalPulls: state.totalPulls + 1);

    if (rarity == 5) {
      final resolution = featuredResolver.resolveFiveStar(
        banner: banner,
        state: nextState,
        random: randomizer,
      );
      result = PullResult(
        pullIndex: nextState.totalPulls,
        rarity: 5,
        itemName: resolution.itemName,
        itemType: resolution.itemType,
        wasFeatured: resolution.wasFeatured,
        wasGuaranteed: resolution.wasGuaranteed,
        pityBefore: pityBefore,
        pityAfter: 0,
        timestamp: DateTime.now(),
      );
      nextState = nextState.copyWith(
        pity5: 0,
        pity4: 0,
        guaranteedFeatured5: resolution.nextGuaranteedFeatured5,
        history: [...nextState.history, result],
      );
    } else if (rarity == 4) {
      final resolution = featuredResolver.resolveFourStar(
        banner: banner,
        state: nextState,
        random: randomizer,
      );
      result = PullResult(
        pullIndex: nextState.totalPulls,
        rarity: 4,
        itemName: resolution.itemName,
        itemType: resolution.itemType,
        wasFeatured: resolution.wasFeatured,
        wasGuaranteed: resolution.wasGuaranteed,
        pityBefore: pityBefore,
        pityAfter: state.pity5 + 1,
        timestamp: DateTime.now(),
      );
      nextState = nextState.copyWith(
        pity5: state.pity5 + 1,
        pity4: 0,
        guaranteedFeatured4: resolution.nextGuaranteedFeatured4,
        history: [...nextState.history, result],
      );
    } else {
      result = PullResult(
        pullIndex: nextState.totalPulls,
        rarity: 3,
        itemName: '3★ 武器',
        itemType: ItemType.weapon,
        wasFeatured: false,
        wasGuaranteed: false,
        pityBefore: pityBefore,
        pityAfter: state.pity5 + 1,
        timestamp: DateTime.now(),
      );
      nextState = nextState.copyWith(
        pity5: state.pity5 + 1,
        pity4: state.pity4 + 1,
        history: [...nextState.history, result],
      );
    }

    return PullBatchResult(updatedState: nextState, results: [result]);
  }

  PullBatchResult runTenPull(
    Banner banner,
    SessionBannerState state, {
    Random? random,
  }) {
    final randomizer = random ?? Random();
    var current = state;
    final results = <PullResult>[];
    for (var i = 0; i < 10; i++) {
      final batch = runSinglePull(banner, current, random: randomizer);
      current = batch.updatedState;
      results.addAll(batch.results);
    }
    return PullBatchResult(updatedState: current, results: results);
  }
}
