import '../../banners/domain/banner_models.dart';
import '../../simulator/domain/simulator_models.dart';
import 'analysis_models.dart';

class GoalProgress {
  const GoalProgress({
    required this.featuredCharacters,
    required this.featuredWeapons,
  });

  final int featuredCharacters;
  final int featuredWeapons;
}

class PullGoalEvaluator {
  const PullGoalEvaluator();

  GoalProgress progressFor(Banner banner, List<PullResult> results) {
    var featuredCharacters = 0;
    var featuredWeapons = 0;

    for (final result in results) {
      if (!result.wasFeatured || result.rarity != 5) {
        continue;
      }
      if (result.itemType == ItemType.character) {
        featuredCharacters++;
      } else {
        featuredWeapons++;
      }
    }

    return GoalProgress(
      featuredCharacters: featuredCharacters,
      featuredWeapons: featuredWeapons,
    );
  }

  bool isTargetReached({
    required Banner banner,
    required List<PullResult> results,
    required AnalysisTargetConfig target,
  }) {
    if (!target.enabled) {
      return false;
    }
    final progress = progressFor(banner, results);
    switch (target.type) {
      case AnalysisTargetType.featuredCharacterX1:
        return progress.featuredCharacters >= 1;
      case AnalysisTargetType.featuredCharacterXN:
        return progress.featuredCharacters >= target.copies;
      case AnalysisTargetType.signatureWeaponX1:
        return progress.featuredWeapons >= 1;
      case AnalysisTargetType.characterAndWeaponCombo:
        return progress.featuredCharacters >= 1 &&
            progress.featuredWeapons >= 1;
    }
  }

  int? pullsToReachTarget({
    required Banner banner,
    required List<PullResult> results,
    required AnalysisTargetConfig target,
  }) {
    if (!target.enabled) {
      return null;
    }
    final collected = <PullResult>[];
    for (final result in results) {
      collected.add(result);
      if (isTargetReached(banner: banner, results: collected, target: target)) {
        return result.pullIndex;
      }
    }
    return null;
  }
}
