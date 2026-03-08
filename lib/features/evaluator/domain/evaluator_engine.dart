import 'dart:math';

import '../../banners/domain/banner_models.dart';
import '../../simulator/domain/simulation_engine.dart';
import '../../simulator/domain/simulator_models.dart';
import 'evaluator_models.dart';

class PullBudgetCalculator {
  int calculate(ResourceInput input) => input.totalPulls;
}

class GoalEvaluator {
  bool isSuccess({
    required GoalConfig goal,
    required List<PullResult> results,
  }) {
    final featuredFiveStars = results
        .where((result) => result.rarity == 5 && result.wasFeatured)
        .length;

    switch (goal.type) {
      case GoalType.oneFeaturedCharacter:
        return featuredFiveStars >= 1;
      case GoalType.nCopiesCharacter:
        return featuredFiveStars >= goal.copies;
      case GoalType.signatureWeapon:
        return featuredFiveStars >= 1;
      case GoalType.characterAndWeapon:
        return featuredFiveStars >= 2;
    }
  }
}

class MonteCarloRunner {
  MonteCarloRunner({PullExecutor? pullExecutor, GoalEvaluator? goalEvaluator})
    : pullExecutor = pullExecutor ?? PullExecutor(),
      goalEvaluator = goalEvaluator ?? GoalEvaluator();

  final PullExecutor pullExecutor;
  final GoalEvaluator goalEvaluator;

  EvaluationResult run(EvaluationRequest request) {
    final budgets = <int>[];
    final histogram = List<int>.filled(10, 0);
    var successes = 0;

    for (var trial = 0; trial < request.mode.trials; trial++) {
      var state = SessionBannerState(
        bannerId: request.banner.simulationSessionKey,
        pity5: request.initialPity5,
        pity4: request.initialPity4,
        guaranteedFeatured5: request.guaranteedFeatured5,
      );
      final random = Random(9000 + trial);
      final budget = request.resourceInput.totalPulls;

      for (var i = 0; i < budget; i++) {
        state = pullExecutor
            .runSinglePull(request.banner, state, random: random)
            .updatedState;
        if (goalEvaluator.isSuccess(
          goal: request.goalConfig,
          results: state.history,
        )) {
          successes++;
          budgets.add(i + 1);
          histogram[min(9, ((i + 1) / max(1, budget) * 10).floor())]++;
          break;
        }
      }
    }

    budgets.sort();
    final average = budgets.isEmpty
        ? request.resourceInput.totalPulls.toDouble()
        : budgets.reduce((a, b) => a + b) / budgets.length;
    final median = budgets.isEmpty
        ? request.resourceInput.totalPulls
        : budgets[budgets.length ~/ 2];
    final p90 = budgets.isEmpty
        ? request.resourceInput.totalPulls
        : budgets[(budgets.length * 0.9).floor().clamp(0, budgets.length - 1)];
    final successRate = successes / request.mode.trials;

    return EvaluationResult(
      successRate: successRate,
      averagePullsNeeded: average,
      medianPullsNeeded: median,
      p90PullsNeeded: p90,
      recommendation: RecommendationEngine().labelFor(successRate),
      distribution: DistributionSummary(
        buckets: histogram,
        successes: successes,
        failures: request.mode.trials - successes,
      ),
    );
  }
}

class RecommendationEngine {
  String labelFor(double successRate) {
    if (successRate >= 0.8) {
      return '安全可抽';
    }
    if (successRate >= 0.6) {
      return '風險可接受';
    }
    if (successRate >= 0.35) {
      return '偏高風險';
    }
    return '非常危險';
  }
}

class LuckForecastEngine {
  LuckForecast run(Banner banner) {
    final request = EvaluationRequest(
      banner: banner,
      resourceInput: const ResourceInput(directPulls: 80),
      goalConfig: const GoalConfig(type: GoalType.oneFeaturedCharacter),
      initialPity5: 0,
      initialPity4: 0,
      guaranteedFeatured5: false,
      mode: SimulationMode.quick,
    );
    final result = MonteCarloRunner().run(request);
    final grade = switch (result.successRate) {
      >= 0.8 => 'SSR',
      >= 0.65 => 'S',
      >= 0.5 => 'A',
      >= 0.35 => 'B',
      _ => 'C',
    };
    return LuckForecast(
      grade: grade,
      verdict: '以 80 抽測試池估算，你的歐氣評級為 $grade。',
      successRate: result.successRate,
    );
  }
}

class LuckForecast {
  const LuckForecast({
    required this.grade,
    required this.verdict,
    required this.successRate,
  });

  final String grade;
  final String verdict;
  final double successRate;
}
