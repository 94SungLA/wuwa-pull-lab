import 'dart:math';

import '../../simulator/domain/simulation_engine.dart';
import '../../simulator/domain/simulator_models.dart';
import 'analysis_models.dart';
import 'goal_evaluator.dart';
import 'statistics_helpers.dart';

class MonteCarloRiskEngine {
  MonteCarloRiskEngine({
    PullExecutor? pullExecutor,
    PullGoalEvaluator? goalEvaluator,
  }) : pullExecutor = pullExecutor ?? PullExecutor(),
       goalEvaluator = goalEvaluator ?? const PullGoalEvaluator();

  final PullExecutor pullExecutor;
  final PullGoalEvaluator goalEvaluator;

  MonteCarloResult run(MonteCarloInput input) {
    final successPullCosts = <int>[];
    final budget = input.availablePulls.clamp(0, 2000);

    for (var trial = 0; trial < input.resolvedTrialCount; trial++) {
      var state = SessionBannerState(
        bannerId: input.banner.simulationSessionKey,
        pity5: input.initialPity5,
        pity4: input.initialPity4,
        guaranteedFeatured5: input.guaranteedFeatured5,
      );
      final random = Random(5100 + trial);

      for (var i = 0; i < budget; i++) {
        state = pullExecutor
            .runSinglePull(input.banner, state, random: random)
            .updatedState;
        if (goalEvaluator.isTargetReached(
          banner: input.banner,
          results: state.history,
          target: input.target,
        )) {
          successPullCosts.add(i + 1);
          break;
        }
      }
    }

    final successCount = successPullCosts.length;
    final failureCount = input.resolvedTrialCount - successCount;
    final buckets = buildPullBuckets(successPullCosts, budget: budget);
    final percentiles = buildPercentileStats(successPullCosts);
    final sortedSuccessPullCosts = [...successPullCosts]..sort();

    return MonteCarloResult(
      trials: input.resolvedTrialCount,
      successCount: successCount,
      failureCount: failureCount,
      successProbability: input.resolvedTrialCount == 0
          ? 0
          : successCount / input.resolvedTrialCount,
      averagePullsNeeded: averageInt(successPullCosts),
      percentiles: percentiles,
      minimumPulls: sortedSuccessPullCosts.isEmpty
          ? null
          : sortedSuccessPullCosts.first,
      maximumPulls: sortedSuccessPullCosts.isEmpty
          ? null
          : sortedSuccessPullCosts.last,
      mostCommonBucket: mostCommonBucket(buckets),
      buckets: buckets,
      recommendation: _buildRecommendation(
        input.resolvedTrialCount == 0
            ? 0
            : successCount / input.resolvedTrialCount,
      ),
    );
  }

  RecommendationSummary _buildRecommendation(double successProbability) {
    if (successProbability >= 0.85) {
      return const RecommendationSummary(
        label: 'Safe to pull',
        description: '成功率很高，可以視為相對安全的投入區間。',
      );
    }
    if (successProbability >= 0.6) {
      return const RecommendationSummary(
        label: 'Reasonable risk',
        description: '有一定風險，但仍在合理承受範圍。',
      );
    }
    if (successProbability >= 0.35) {
      return const RecommendationSummary(
        label: 'Risky',
        description: '成功率偏低，建議保守評估資源再抽。',
      );
    }
    return const RecommendationSummary(
      label: 'Very risky',
      description: '高風險區間，建議先存資源。',
    );
  }
}
