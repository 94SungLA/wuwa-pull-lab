import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../banners/domain/banner_models.dart';
import '../domain/simulation_engine.dart';
import '../domain/simulator_models.dart';

final pullExecutorProvider = Provider<PullExecutor>((ref) => PullExecutor());

class SimulatorController extends FamilyNotifier<SessionBannerState, String> {
  late final Random _random;

  @override
  SessionBannerState build(String sessionKey) {
    _random = kDebugMode ? Random(3108) : Random();
    return SessionBannerState(bannerId: sessionKey);
  }

  void updateInputs({
    required int pity5,
    required int pity4,
    required bool guaranteedFeatured5,
  }) {
    state = state.copyWith(
      pity5: pity5,
      pity4: pity4,
      guaranteedFeatured5: guaranteedFeatured5,
    );
  }

  PullBatchResult singlePull(Banner banner) {
    final batch = ref
        .read(pullExecutorProvider)
        .runSinglePull(banner, state, random: _random);
    state = batch.updatedState;
    return batch;
  }

  PullBatchResult tenPull(Banner banner) {
    final batch = ref
        .read(pullExecutorProvider)
        .runTenPull(banner, state, random: _random);
    state = batch.updatedState;
    return batch;
  }

  void reset() {
    state = SessionBannerState(bannerId: state.bannerId);
  }
}

final simulatorControllerProvider =
    NotifierProviderFamily<SimulatorController, SessionBannerState, String>(
      SimulatorController.new,
    );
