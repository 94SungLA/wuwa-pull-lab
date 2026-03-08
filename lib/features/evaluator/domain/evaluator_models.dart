import '../../banners/domain/banner_models.dart';

enum GoalType {
  oneFeaturedCharacter,
  nCopiesCharacter,
  signatureWeapon,
  characterAndWeapon,
}

enum SimulationMode {
  quick(1000),
  normal(10000);

  const SimulationMode(this.trials);
  final int trials;
}

class ResourceInput {
  const ResourceInput({this.astrite = 0, this.tides = 0, this.directPulls = 0});

  final int astrite;
  final int tides;
  final int directPulls;

  int get totalPulls => astrite ~/ 160 + tides + directPulls;
}

class GoalConfig {
  const GoalConfig({required this.type, this.copies = 1});

  final GoalType type;
  final int copies;
}

class EvaluationResult {
  const EvaluationResult({
    required this.successRate,
    required this.averagePullsNeeded,
    required this.medianPullsNeeded,
    required this.p90PullsNeeded,
    required this.recommendation,
    required this.distribution,
  });

  final double successRate;
  final double averagePullsNeeded;
  final int medianPullsNeeded;
  final int p90PullsNeeded;
  final String recommendation;
  final DistributionSummary distribution;
}

class DistributionSummary {
  const DistributionSummary({
    required this.buckets,
    required this.successes,
    required this.failures,
  });

  final List<int> buckets;
  final int successes;
  final int failures;
}

class EvaluationRequest {
  const EvaluationRequest({
    required this.banner,
    required this.resourceInput,
    required this.goalConfig,
    required this.initialPity5,
    required this.initialPity4,
    required this.guaranteedFeatured5,
    required this.mode,
  });

  final Banner banner;
  final ResourceInput resourceInput;
  final GoalConfig goalConfig;
  final int initialPity5;
  final int initialPity4;
  final bool guaranteedFeatured5;
  final SimulationMode mode;
}
