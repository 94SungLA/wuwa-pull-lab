import '../../banners/domain/banner_models.dart';
import '../../simulator/domain/simulator_models.dart';

enum AnalysisTab { history, monteCarlo }

enum AnalysisTargetType {
  featuredCharacterX1,
  featuredCharacterXN,
  signatureWeaponX1,
  characterAndWeaponCombo,
}

enum MonteCarloMode {
  quick(1000),
  normal(10000),
  debug(1000);

  const MonteCarloMode(this.defaultTrials);
  final int defaultTrials;
}

class AnalysisTargetConfig {
  const AnalysisTargetConfig({
    required this.type,
    this.copies = 1,
    this.enabled = false,
  });

  final AnalysisTargetType type;
  final int copies;
  final bool enabled;

  AnalysisTargetConfig copyWith({
    AnalysisTargetType? type,
    int? copies,
    bool? enabled,
  }) {
    return AnalysisTargetConfig(
      type: type ?? this.type,
      copies: copies ?? this.copies,
      enabled: enabled ?? this.enabled,
    );
  }
}

class MonteCarloInput {
  const MonteCarloInput({
    required this.banner,
    required this.availablePulls,
    required this.initialPity5,
    required this.initialPity4,
    required this.guaranteedFeatured5,
    required this.target,
    required this.mode,
    this.debugTrialCount,
  });

  final Banner banner;
  final int availablePulls;
  final int initialPity5;
  final int initialPity4;
  final bool guaranteedFeatured5;
  final AnalysisTargetConfig target;
  final MonteCarloMode mode;
  final int? debugTrialCount;

  int get resolvedTrialCount {
    if (mode == MonteCarloMode.debug && debugTrialCount != null) {
      return debugTrialCount!.clamp(1, 50000);
    }
    return mode.defaultTrials;
  }
}

class DistributionBucket {
  const DistributionBucket({
    required this.label,
    required this.startPull,
    required this.endPull,
    required this.count,
  });

  final String label;
  final int startPull;
  final int endPull;
  final int count;
}

class PercentileStats {
  const PercentileStats({
    required this.median,
    required this.p80,
    required this.p90,
  });

  final int? median;
  final int? p80;
  final int? p90;
}

class RecommendationSummary {
  const RecommendationSummary({required this.label, required this.description});

  final String label;
  final String description;
}

class MonteCarloResult {
  const MonteCarloResult({
    required this.trials,
    required this.successCount,
    required this.failureCount,
    required this.successProbability,
    required this.averagePullsNeeded,
    required this.percentiles,
    required this.minimumPulls,
    required this.maximumPulls,
    required this.mostCommonBucket,
    required this.buckets,
    required this.recommendation,
  });

  final int trials;
  final int successCount;
  final int failureCount;
  final double successProbability;
  final double? averagePullsNeeded;
  final PercentileStats percentiles;
  final int? minimumPulls;
  final int? maximumPulls;
  final DistributionBucket? mostCommonBucket;
  final List<DistributionBucket> buckets;
  final RecommendationSummary recommendation;
}

class GoalEfficiencyStats {
  const GoalEfficiencyStats({
    required this.targetReached,
    required this.pullsSpentToReachTarget,
    required this.bestSampleCost,
    required this.worstSampleCost,
  });

  final bool targetReached;
  final int? pullsSpentToReachTarget;
  final int? bestSampleCost;
  final int? worstSampleCost;
}

class BasicPullStats {
  const BasicPullStats({
    required this.totalPulls,
    required this.fiveStarCount,
    required this.fourStarCount,
    required this.averagePullsPerFiveStar,
    required this.averagePullsPerFourStar,
  });

  final int totalPulls;
  final int fiveStarCount;
  final int fourStarCount;
  final double? averagePullsPerFiveStar;
  final double? averagePullsPerFourStar;
}

class PityStats {
  const PityStats({
    required this.earliestFiveStarPity,
    required this.latestFiveStarPity,
    required this.averageFiveStarPity,
  });

  final int? earliestFiveStarPity;
  final int? latestFiveStarPity;
  final double? averageFiveStarPity;
}

class FiftyFiftyStats {
  const FiftyFiftyStats({
    required this.wins,
    required this.losses,
    required this.featuredFiveStarCount,
    required this.offBannerFiveStarCount,
    required this.winRate,
  });

  final int wins;
  final int losses;
  final int featuredFiveStarCount;
  final int offBannerFiveStarCount;
  final double? winRate;
}

class LuckReport {
  const LuckReport({
    required this.grade,
    required this.verdict,
    required this.score,
  });

  final String grade;
  final String verdict;
  final double score;
}

class PullHistoryAnalysis {
  const PullHistoryAnalysis({
    required this.basicStats,
    required this.pityStats,
    required this.fiftyFiftyStats,
    required this.currentGuaranteeSummary,
    required this.luckReport,
    required this.goalEfficiency,
    required this.recentPulls,
  });

  final BasicPullStats basicStats;
  final PityStats pityStats;
  final FiftyFiftyStats fiftyFiftyStats;
  final String currentGuaranteeSummary;
  final LuckReport luckReport;
  final GoalEfficiencyStats? goalEfficiency;
  final List<PullResult> recentPulls;
}
