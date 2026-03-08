import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../banners/domain/banner_models.dart';
import '../../simulator/domain/simulator_models.dart';
import '../domain/analysis_models.dart';
import '../domain/history_analyzer.dart';
import '../domain/monte_carlo_engine.dart';

final pullHistoryAnalyzerProvider = Provider<PullHistoryAnalyzer>((ref) {
  return const PullHistoryAnalyzer();
});

final monteCarloRiskEngineProvider = Provider<MonteCarloRiskEngine>((ref) {
  return MonteCarloRiskEngine();
});

class AnalysisFormState {
  const AnalysisFormState({
    required this.bannerId,
    required this.availablePulls,
    required this.pity5,
    required this.pity4,
    required this.guaranteedFeatured5,
    required this.target,
    required this.mode,
    required this.customTrialCount,
    this.result = const AsyncData(null),
  });

  final String bannerId;
  final int availablePulls;
  final int pity5;
  final int pity4;
  final bool guaranteedFeatured5;
  final AnalysisTargetConfig target;
  final MonteCarloMode mode;
  final int? customTrialCount;
  final AsyncValue<MonteCarloResult?> result;

  AnalysisFormState copyWith({
    String? bannerId,
    int? availablePulls,
    int? pity5,
    int? pity4,
    bool? guaranteedFeatured5,
    AnalysisTargetConfig? target,
    MonteCarloMode? mode,
    int? customTrialCount,
    AsyncValue<MonteCarloResult?>? result,
  }) {
    return AnalysisFormState(
      bannerId: bannerId ?? this.bannerId,
      availablePulls: availablePulls ?? this.availablePulls,
      pity5: pity5 ?? this.pity5,
      pity4: pity4 ?? this.pity4,
      guaranteedFeatured5: guaranteedFeatured5 ?? this.guaranteedFeatured5,
      target: target ?? this.target,
      mode: mode ?? this.mode,
      customTrialCount: customTrialCount ?? this.customTrialCount,
      result: result ?? this.result,
    );
  }
}

class AnalysisFormController
    extends AutoDisposeFamilyNotifier<AnalysisFormState, Banner> {
  @override
  AnalysisFormState build(Banner banner) {
    return AnalysisFormState(
      bannerId: banner.bannerId,
      availablePulls: 80,
      pity5: 0,
      pity4: 0,
      guaranteedFeatured5: false,
      target: AnalysisTargetConfig(
        enabled: true,
        type: banner.bannerType == BannerType.limitedWeapon
            ? AnalysisTargetType.signatureWeaponX1
            : AnalysisTargetType.featuredCharacterX1,
      ),
      mode: MonteCarloMode.quick,
      customTrialCount: null,
    );
  }

  void syncFromSession(SessionBannerState sessionState) {
    state = state.copyWith(
      pity5: sessionState.pity5,
      pity4: sessionState.pity4,
      guaranteedFeatured5: sessionState.guaranteedFeatured5,
    );
  }

  void setAvailablePulls(int value) {
    state = state.copyWith(availablePulls: value.clamp(0, 2000));
  }

  void setPity5(int value) {
    state = state.copyWith(pity5: value.clamp(0, 79));
  }

  void setPity4(int value) {
    state = state.copyWith(pity4: value.clamp(0, 9));
  }

  void setGuaranteedFeatured5(bool value) {
    state = state.copyWith(guaranteedFeatured5: value);
  }

  void setTargetEnabled(bool value) {
    state = state.copyWith(target: state.target.copyWith(enabled: value));
  }

  void setTargetType(AnalysisTargetType type) {
    state = state.copyWith(target: state.target.copyWith(type: type));
  }

  void setTargetCopies(int copies) {
    state = state.copyWith(
      target: state.target.copyWith(copies: copies.clamp(1, 6)),
    );
  }

  void setMode(MonteCarloMode mode) {
    state = state.copyWith(mode: mode);
  }

  void setCustomTrialCount(int? value) {
    state = state.copyWith(customTrialCount: value);
  }

  Future<void> runMonteCarlo(Banner banner) async {
    state = state.copyWith(result: const AsyncLoading());
    final input = MonteCarloInput(
      banner: banner,
      availablePulls: state.availablePulls,
      initialPity5: state.pity5,
      initialPity4: state.pity4,
      guaranteedFeatured5: state.guaranteedFeatured5,
      target: state.target,
      mode: state.mode,
      debugTrialCount: state.customTrialCount,
    );

    state = state.copyWith(
      result: await AsyncValue.guard(() async {
        return Isolate.run(() => MonteCarloRiskEngine().run(input));
      }),
    );
  }
}

final analysisFormControllerProvider =
    AutoDisposeNotifierProviderFamily<
      AnalysisFormController,
      AnalysisFormState,
      Banner
    >(AnalysisFormController.new);

final pullHistoryAnalysisProvider = Provider.autoDispose
    .family<
      PullHistoryAnalysis,
      ({
        Banner banner,
        SessionBannerState sessionState,
        AnalysisTargetConfig target,
        MonteCarloResult? monteCarloResult,
      })
    >((ref, input) {
      return ref
          .read(pullHistoryAnalyzerProvider)
          .analyze(
            banner: input.banner,
            sessionState: input.sessionState,
            target: input.target,
            bestSampleCost: input.monteCarloResult?.minimumPulls,
            worstSampleCost: input.monteCarloResult?.maximumPulls,
          );
    });
