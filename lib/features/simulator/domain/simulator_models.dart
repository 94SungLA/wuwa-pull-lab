import '../../banners/domain/banner_models.dart';

class SessionBannerState {
  const SessionBannerState({
    required this.bannerId,
    this.pity5 = 0,
    this.pity4 = 0,
    this.guaranteedFeatured5 = false,
    this.guaranteedFeatured4 = false,
    this.totalPulls = 0,
    this.history = const [],
  });

  final String bannerId;
  final int pity5;
  final int pity4;
  final bool guaranteedFeatured5;
  final bool guaranteedFeatured4;
  final int totalPulls;
  final List<PullResult> history;

  SessionBannerState copyWith({
    int? pity5,
    int? pity4,
    bool? guaranteedFeatured5,
    bool? guaranteedFeatured4,
    int? totalPulls,
    List<PullResult>? history,
  }) {
    return SessionBannerState(
      bannerId: bannerId,
      pity5: pity5 ?? this.pity5,
      pity4: pity4 ?? this.pity4,
      guaranteedFeatured5: guaranteedFeatured5 ?? this.guaranteedFeatured5,
      guaranteedFeatured4: guaranteedFeatured4 ?? this.guaranteedFeatured4,
      totalPulls: totalPulls ?? this.totalPulls,
      history: history ?? this.history,
    );
  }
}

class PullResult {
  const PullResult({
    required this.pullIndex,
    required this.rarity,
    required this.itemName,
    required this.itemType,
    required this.wasFeatured,
    required this.wasGuaranteed,
    required this.pityBefore,
    required this.pityAfter,
    required this.timestamp,
  });

  final int pullIndex;
  final int rarity;
  final String itemName;
  final ItemType itemType;
  final bool wasFeatured;
  final bool wasGuaranteed;
  final int pityBefore;
  final int pityAfter;
  final DateTime timestamp;
}

class PullBatchResult {
  const PullBatchResult({required this.updatedState, required this.results});

  final SessionBannerState updatedState;
  final List<PullResult> results;
}

class SimulationConfig {
  const SimulationConfig({this.seed, this.debugDeterministic = false});

  final int? seed;
  final bool debugDeterministic;
}
