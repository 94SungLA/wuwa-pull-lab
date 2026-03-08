import '../../banners/domain/banner_models.dart';
import '../../simulator/domain/simulator_models.dart';
import 'analysis_models.dart';
import 'goal_evaluator.dart';
import 'statistics_helpers.dart';

class PullHistoryAnalyzer {
  const PullHistoryAnalyzer({PullGoalEvaluator? goalEvaluator})
    : goalEvaluator = goalEvaluator ?? const PullGoalEvaluator();

  final PullGoalEvaluator goalEvaluator;

  PullHistoryAnalysis analyze({
    required Banner banner,
    required SessionBannerState sessionState,
    AnalysisTargetConfig? target,
    int? bestSampleCost,
    int? worstSampleCost,
  }) {
    final history = sessionState.history;
    final fiveStars = history.where((result) => result.rarity == 5).toList();
    final fourStars = history.where((result) => result.rarity == 4).toList();
    final fiveStarPities = fiveStars
        .map((result) => result.pityBefore + 1)
        .toList(growable: false);
    final averageFiveStarPity = averageInt(fiveStarPities);
    final featuredFiveStarCount = fiveStars
        .where((result) => result.wasFeatured)
        .length;
    final offBannerFiveStarCount = fiveStars
        .where((result) => !result.wasFeatured)
        .length;
    final wins = fiveStars
        .where(
          (result) =>
              result.wasFeatured &&
              !result.wasGuaranteed &&
              banner.bannerType == BannerType.limitedCharacter,
        )
        .length;
    final losses = fiveStars
        .where(
          (result) =>
              !result.wasFeatured &&
              banner.bannerType == BannerType.limitedCharacter,
        )
        .length;
    final attempts = wins + losses;
    final goalEfficiency = target == null || !target.enabled
        ? null
        : GoalEfficiencyStats(
            targetReached: goalEvaluator.isTargetReached(
              banner: banner,
              results: history,
              target: target,
            ),
            pullsSpentToReachTarget: goalEvaluator.pullsToReachTarget(
              banner: banner,
              results: history,
              target: target,
            ),
            bestSampleCost: bestSampleCost,
            worstSampleCost: worstSampleCost,
          );

    return PullHistoryAnalysis(
      basicStats: BasicPullStats(
        totalPulls: history.length,
        fiveStarCount: fiveStars.length,
        fourStarCount: fourStars.length,
        averagePullsPerFiveStar: fiveStars.isEmpty
            ? null
            : history.length / fiveStars.length,
        averagePullsPerFourStar: fourStars.isEmpty
            ? null
            : history.length / fourStars.length,
      ),
      pityStats: PityStats(
        earliestFiveStarPity: fiveStarPities.isEmpty
            ? null
            : fiveStarPities.reduce((a, b) => a < b ? a : b),
        latestFiveStarPity: fiveStarPities.isEmpty ? null : fiveStarPities.last,
        averageFiveStarPity: averageFiveStarPity,
      ),
      fiftyFiftyStats: FiftyFiftyStats(
        wins: wins,
        losses: losses,
        featuredFiveStarCount: featuredFiveStarCount,
        offBannerFiveStarCount: offBannerFiveStarCount,
        winRate: attempts == 0 ? null : wins / attempts,
      ),
      currentGuaranteeSummary: banner.bannerType == BannerType.limitedWeapon
          ? '武器池 5★ 為定軌直出當期，不適用角色 50/50。'
          : sessionState.guaranteedFeatured5
          ? '目前為大保底，下次 5★ 必中當期 UP'
          : '目前不是大保底，下次 5★ 仍需判定 50/50',
      luckReport: _buildLuckReport(
        averageFiveStarPity: averageFiveStarPity,
        winRate: attempts == 0 ? null : wins / attempts,
        offBannerFiveStarCount: offBannerFiveStarCount,
      ),
      goalEfficiency: goalEfficiency,
      recentPulls: history.reversed.take(12).toList(growable: false),
    );
  }

  LuckReport _buildLuckReport({
    required double? averageFiveStarPity,
    required double? winRate,
    required int offBannerFiveStarCount,
  }) {
    final pityScore = averageFiveStarPity == null
        ? 50.0
        : (100 - ((averageFiveStarPity - 40).clamp(0, 40) / 40 * 100));
    final fiftyScore = winRate == null ? 50.0 : winRate * 100;
    final offBannerPenalty = (offBannerFiveStarCount * 8).clamp(0, 24);
    final score = (pityScore * 0.65 + fiftyScore * 0.35 - offBannerPenalty)
        .clamp(0, 100)
        .toDouble();

    if (score >= 92) {
      return LuckReport(grade: 'SSS', verdict: '歐到離譜', score: score);
    }
    if (score >= 80) {
      return LuckReport(grade: 'S', verdict: '今天還算能抽', score: score);
    }
    if (score >= 68) {
      return LuckReport(grade: 'A', verdict: '手感不錯，可以觀察續抽', score: score);
    }
    if (score >= 55) {
      return LuckReport(grade: 'B', verdict: '普通發揮，別太上頭', score: score);
    }
    if (score >= 40) {
      return LuckReport(grade: 'C', verdict: '建議觀望', score: score);
    }
    return LuckReport(grade: 'D', verdict: '你今天先冷靜', score: score);
  }
}
