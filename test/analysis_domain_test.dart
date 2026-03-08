import 'package:iosdemoapp/features/analysis/domain/analysis_models.dart';
import 'package:iosdemoapp/features/analysis/domain/goal_evaluator.dart';
import 'package:iosdemoapp/features/analysis/domain/history_analyzer.dart';
import 'package:iosdemoapp/features/analysis/domain/monte_carlo_engine.dart';
import 'package:iosdemoapp/features/analysis/domain/statistics_helpers.dart';
import 'package:iosdemoapp/features/banners/domain/banner_models.dart';
import 'package:iosdemoapp/features/simulator/domain/simulator_models.dart';
import 'package:test/test.dart';

void main() {
  final characterBanner = Banner(
    bannerId: 'character_banner',
    bannerType: BannerType.limitedCharacter,
    name: 'Character',
    startAt: DateTime.utc(2026),
    endAt: DateTime.utc(2026, 12, 31),
    featuredFiveStars: const [
      FeaturedItem(
        id: 'featured_char',
        name: 'Featured Char',
        rarity: 5,
        itemType: ItemType.character,
      ),
    ],
    featuredFourStars: const [
      FeaturedItem(
        id: 'featured_four',
        name: 'Featured Four',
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
      pitySharedGroup: 'character_group',
    ),
    media: const BannerMedia(),
  );

  test('history analyzer computes average pity and 50/50 win rate', () {
    final session = SessionBannerState(
      bannerId: 'character_group',
      guaranteedFeatured5: true,
      history: [
        PullResult(
          pullIndex: 31,
          rarity: 5,
          itemName: 'Featured Char',
          itemType: ItemType.character,
          wasFeatured: true,
          wasGuaranteed: false,
          pityBefore: 30,
          pityAfter: 0,
          timestamp: DateTime.utc(2026),
        ),
        PullResult(
          pullIndex: 71,
          rarity: 5,
          itemName: '常駐 5★ 角色',
          itemType: ItemType.character,
          wasFeatured: false,
          wasGuaranteed: false,
          pityBefore: 70,
          pityAfter: 0,
          timestamp: DateTime.utc(2026),
        ),
        PullResult(
          pullIndex: 80,
          rarity: 4,
          itemName: 'Featured Four',
          itemType: ItemType.character,
          wasFeatured: true,
          wasGuaranteed: false,
          pityBefore: 8,
          pityAfter: 9,
          timestamp: DateTime.utc(2026),
        ),
      ],
    );

    final analysis = const PullHistoryAnalyzer().analyze(
      banner: characterBanner,
      sessionState: session,
      target: const AnalysisTargetConfig(
        enabled: true,
        type: AnalysisTargetType.featuredCharacterX1,
      ),
      bestSampleCost: 45,
      worstSampleCost: 130,
    );

    expect(analysis.basicStats.totalPulls, 3);
    expect(analysis.pityStats.earliestFiveStarPity, 31);
    expect(analysis.pityStats.latestFiveStarPity, 71);
    expect(analysis.pityStats.averageFiveStarPity, closeTo(51.0, 0.001));
    expect(analysis.fiftyFiftyStats.wins, 1);
    expect(analysis.fiftyFiftyStats.losses, 1);
    expect(analysis.fiftyFiftyStats.featuredFiveStarCount, 1);
    expect(analysis.fiftyFiftyStats.offBannerFiveStarCount, 1);
    expect(analysis.fiftyFiftyStats.winRate, closeTo(0.5, 0.0001));
    expect(analysis.goalEfficiency?.targetReached, isTrue);
    expect(analysis.goalEfficiency?.bestSampleCost, 45);
    expect(analysis.goalEfficiency?.worstSampleCost, 130);
  });

  test('percentile helpers compute expected values', () {
    final stats = buildPercentileStats([10, 20, 30, 40, 50]);
    expect(stats.median, 30);
    expect(stats.p80, 40);
    expect(stats.p90, 50);
  });

  test('goal evaluator validates character and weapon combo target', () {
    const evaluator = PullGoalEvaluator();
    final reached = evaluator.isTargetReached(
      banner: characterBanner,
      target: const AnalysisTargetConfig(
        enabled: true,
        type: AnalysisTargetType.characterAndWeaponCombo,
      ),
      results: [
        PullResult(
          pullIndex: 10,
          rarity: 5,
          itemName: 'Featured Char',
          itemType: ItemType.character,
          wasFeatured: true,
          wasGuaranteed: false,
          pityBefore: 9,
          pityAfter: 0,
          timestamp: DateTime.utc(2026),
        ),
        PullResult(
          pullIndex: 32,
          rarity: 5,
          itemName: 'Featured Weapon',
          itemType: ItemType.weapon,
          wasFeatured: true,
          wasGuaranteed: true,
          pityBefore: 21,
          pityAfter: 0,
          timestamp: DateTime.utc(2026),
        ),
      ],
    );
    expect(reached, isTrue);
  });

  test(
    'monte carlo summary is deterministic for guaranteed one-pull target',
    () {
      final weaponBanner = Banner(
        bannerId: 'weapon_banner',
        bannerType: BannerType.limitedWeapon,
        name: 'Weapon',
        startAt: DateTime.utc(2026),
        endAt: DateTime.utc(2026, 12, 31),
        featuredFiveStars: const [
          FeaturedItem(
            id: 'weapon',
            name: 'Weapon',
            rarity: 5,
            itemType: ItemType.weapon,
          ),
        ],
        featuredFourStars: const [],
        pityRules: const PityRules(
          hardPity5: 1,
          hardPity4: 10,
          baseRate5: 0,
          baseRate4: 0,
          featured5GuaranteeMode: FeaturedGuaranteeMode.alwaysFeatured,
          featured4GuaranteeMode: 'featured_on_next_miss',
          pitySharedGroup: 'weapon_group',
        ),
        media: const BannerMedia(),
      );

      final result = MonteCarloRiskEngine().run(
        MonteCarloInput(
          banner: weaponBanner,
          availablePulls: 1,
          initialPity5: 0,
          initialPity4: 0,
          guaranteedFeatured5: false,
          target: const AnalysisTargetConfig(
            enabled: true,
            type: AnalysisTargetType.signatureWeaponX1,
          ),
          mode: MonteCarloMode.quick,
        ),
      );

      expect(result.successProbability, 1.0);
      expect(result.averagePullsNeeded, 1.0);
      expect(result.percentiles.median, 1);
      expect(result.minimumPulls, 1);
      expect(result.maximumPulls, 1);
      expect(result.recommendation.label, 'Safe to pull');
    },
  );
}
