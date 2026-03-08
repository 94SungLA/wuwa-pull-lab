import 'package:iosdemoapp/features/banners/domain/banner_models.dart';
import 'package:iosdemoapp/features/evaluator/domain/evaluator_engine.dart';
import 'package:iosdemoapp/features/evaluator/domain/evaluator_models.dart';
import 'package:test/test.dart';

void main() {
  test('pull budget calculator converts astrite to pulls', () {
    const input = ResourceInput(astrite: 3200, tides: 5, directPulls: 2);
    expect(PullBudgetCalculator().calculate(input), 27);
  });

  test('recommendation thresholds map correctly', () {
    final engine = RecommendationEngine();
    expect(engine.labelFor(0.85), '安全可抽');
    expect(engine.labelFor(0.65), '風險可接受');
    expect(engine.labelFor(0.4), '偏高風險');
    expect(engine.labelFor(0.2), '非常危險');
  });

  test('luck forecast returns a grade', () {
    final banner = Banner(
      bannerId: 'test',
      bannerType: BannerType.limitedWeapon,
      name: 'Test Banner',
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
      featuredFourStars: const [
        FeaturedItem(
          id: 'weapon4',
          name: 'Weapon 4',
          rarity: 4,
          itemType: ItemType.weapon,
        ),
      ],
      pityRules: const PityRules(
        hardPity5: 80,
        hardPity4: 10,
        baseRate5: 0.008,
        baseRate4: 0.06,
        featured5GuaranteeMode: FeaturedGuaranteeMode.alwaysFeatured,
        featured4GuaranteeMode: 'featured_on_next_miss',
        pitySharedGroup: 'weapon',
      ),
      media: const BannerMedia(),
    );
    final forecast = LuckForecastEngine().run(banner);
    expect(forecast.grade, isNotEmpty);
    expect(forecast.successRate, inInclusiveRange(0.0, 1.0));
  });
}
