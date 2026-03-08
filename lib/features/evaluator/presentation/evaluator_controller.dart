import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../banners/domain/banner_models.dart';
import '../domain/evaluator_engine.dart';
import '../domain/evaluator_models.dart';

final monteCarloRunnerProvider = Provider<MonteCarloRunner>((ref) {
  return MonteCarloRunner();
});

final luckForecastEngineProvider = Provider<LuckForecastEngine>((ref) {
  return LuckForecastEngine();
});

class EvaluatorState {
  const EvaluatorState({
    this.mode = SimulationMode.quick,
    this.result,
    this.isRunning = false,
  });

  final SimulationMode mode;
  final EvaluationResult? result;
  final bool isRunning;

  EvaluatorState copyWith({
    SimulationMode? mode,
    EvaluationResult? result,
    bool? isRunning,
  }) {
    return EvaluatorState(
      mode: mode ?? this.mode,
      result: result ?? this.result,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}

class EvaluatorController extends AutoDisposeNotifier<EvaluatorState> {
  @override
  EvaluatorState build() => const EvaluatorState();

  void setMode(SimulationMode mode) {
    state = state.copyWith(mode: mode);
  }

  Future<void> evaluate({
    required Banner banner,
    required ResourceInput resourceInput,
    required GoalConfig goalConfig,
    required int pity5,
    required int pity4,
    required bool guaranteedFeatured5,
  }) async {
    state = state.copyWith(isRunning: true);
    final result = await Future<EvaluationResult>(() {
      return ref
          .read(monteCarloRunnerProvider)
          .run(
            EvaluationRequest(
              banner: banner,
              resourceInput: resourceInput,
              goalConfig: goalConfig,
              initialPity5: pity5,
              initialPity4: pity4,
              guaranteedFeatured5: guaranteedFeatured5,
              mode: state.mode,
            ),
          );
    });
    state = state.copyWith(result: result, isRunning: false);
  }
}

final evaluatorControllerProvider =
    AutoDisposeNotifierProvider<EvaluatorController, EvaluatorState>(
      EvaluatorController.new,
    );
