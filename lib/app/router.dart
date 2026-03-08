import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart' hide Banner;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/utils/formatters.dart';
import '../features/analysis/domain/analysis_models.dart';
import '../features/analysis/presentation/analysis_page.dart';
import '../features/animation/presentation/summon_showcase.dart';
import '../features/banners/domain/banner_models.dart';
import '../features/banners/presentation/banner_feed_controller.dart';
import '../features/evaluator/domain/evaluator_models.dart';
import '../features/evaluator/presentation/evaluator_controller.dart';
import '../features/simulator/domain/simulator_models.dart';
import '../features/simulator/presentation/simulator_controller.dart';
import 'theme.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomePage(),
        routes: [
          GoRoute(
            path: 'banner/:bannerId',
            builder: (context, state) =>
                BannerDetailPage(bannerId: state.pathParameters['bannerId']!),
          ),
          GoRoute(
            path: 'simulator/:bannerId',
            builder: (context, state) =>
                SimulatorPage(bannerId: state.pathParameters['bannerId']!),
          ),
          GoRoute(
            path: 'analysis/:bannerId',
            builder: (context, state) =>
                AnalysisPage(bannerId: state.pathParameters['bannerId']!),
          ),
          GoRoute(
            path: 'evaluator/:bannerId',
            builder: (context, state) => AnalysisPage(
              bannerId: state.pathParameters['bannerId']!,
              initialTab: AnalysisTab.monteCarlo,
            ),
          ),
          GoRoute(
            path: 'luck/:bannerId',
            builder: (context, state) =>
                LuckTestPage(bannerId: state.pathParameters['bannerId']!),
          ),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
    ],
  );
});

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  String? selectedBannerId;

  @override
  Widget build(BuildContext context) {
    final feedAsync = ref.watch(bannerFeedControllerProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: feedAsync.when(
        data: (feed) {
          final currentBanner =
              feed.bannerById(selectedBannerId ?? '') ?? feed.banners.first;
          final sessionKey = currentBanner.simulationSessionKey;
          final simulatorState = ref.watch(
            simulatorControllerProvider(sessionKey),
          );
          final simulatorNotifier = ref.read(
            simulatorControllerProvider(sessionKey).notifier,
          );

          return Stack(
            children: [
              Positioned.fill(
                child: _FullBleedBannerBackground(
                  item: currentBanner.featuredFiveStars.first,
                  title: currentBanner.name,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.72),
                        Colors.black.withValues(alpha: 0.4),
                        Colors.black.withValues(alpha: 0.64),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.16),
                        Colors.black.withValues(alpha: 0.3),
                      ],
                      radius: 0.95,
                      center: const Alignment(0.45, -0.08),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 14, 18, 18),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: 204,
                        child: _BannerSelectorRail(
                          banners: feed.banners,
                          selectedBannerId: currentBanner.bannerId,
                          onSelected: (banner) {
                            setState(() {
                              selectedBannerId = banner.bannerId;
                            });
                          },
                        ),
                      ),
                      Positioned(
                        left: 228,
                        top: 20,
                        child: SizedBox(
                          width: 430,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.28),
                                  blurRadius: 30,
                                  offset: const Offset(0, 16),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  feed.versionLabel,
                                  style: const TextStyle(
                                    color: Color(0xFFECD28A),
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  currentBanner.bannerType ==
                                          BannerType.limitedWeapon
                                      ? '武器活動喚取'
                                      : '角色活動喚取',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  currentBanner.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        height: 1,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.5,
                                            ),
                                            blurRadius: 18,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                ),
                                const SizedBox(height: 16),
                                _GameRuleText(banner: currentBanner),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: IconButton(
                          onPressed: () => context.push('/settings'),
                          icon: const Icon(Icons.tune),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black.withValues(
                              alpha: 0.42,
                            ),
                            fixedSize: const Size(48, 48),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: _HomeActionCluster(
                          history: simulatorState.history,
                          onHistory: () => context.push(
                            '/analysis/${currentBanner.bannerId}',
                          ),
                          onSinglePull: () async {
                            final batch = simulatorNotifier.singlePull(
                              currentBanner,
                            );
                            if (!context.mounted) return;
                            await showSummonShowcase(
                              context,
                              banner: currentBanner,
                              results: batch.results,
                            );
                          },
                          onTenPull: () async {
                            final batch = simulatorNotifier.tenPull(
                              currentBanner,
                            );
                            if (!context.mounted) return;
                            await showSummonShowcase(
                              context,
                              banner: currentBanner,
                              results: batch.results,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('載入失敗：$error')),
      ),
    );
  }
}

class _HomeActionCluster extends StatelessWidget {
  const _HomeActionCluster({
    required this.history,
    required this.onHistory,
    required this.onSinglePull,
    required this.onTenPull,
  });

  final List<PullResult> history;
  final VoidCallback onHistory;
  final Future<void> Function() onSinglePull;
  final Future<void> Function() onTenPull;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 390,
      height: 52,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RoundHudButton(
            icon: Icons.history_rounded,
            onTap: onHistory,
            tooltip: '抽卡歷史',
            badge: history.isEmpty ? null : '${history.length}',
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _GameActionButton(
              label: '模擬喚取1次',
              count: 'x1',
              onTap: () {
                onSinglePull();
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _GameActionButton(
              label: '模擬喚取10次',
              count: 'x10',
              onTap: () {
                onTenPull();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class BannerDetailPage extends ConsumerWidget {
  const BannerDetailPage({super.key, required this.bannerId});

  final String bannerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banner = ref.watch(selectedBannerProvider(bannerId));
    if (banner == null) {
      return const Scaffold(body: Center(child: Text('找不到卡池資料')));
    }

    return Scaffold(
      appBar: AppBar(title: Text(banner.name)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SectionCard(
            title: '卡池資訊',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _KVLine('類型', _bannerTypeLabel(banner.bannerType)),
                _KVLine('開始', formatDateTime(banner.startAt)),
                _KVLine('結束', formatDateTime(banner.endAt)),
                _KVLine('5★ 保底', '${banner.pityRules.hardPity5} 抽'),
                _KVLine('4★ 保底', '${banner.pityRules.hardPity4} 抽'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'UP 5★',
            child: Column(
              children: banner.featuredFiveStars
                  .map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _FeaturedItemRow(item: item),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'UP 4★',
            child: Column(
              children: banner.featuredFourStars
                  .map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _FeaturedItemRow(item: item),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => context.push('/simulator/${banner.bannerId}'),
            child: const Text('前往模擬抽卡'),
          ),
        ],
      ),
    );
  }
}

class SimulatorPage extends ConsumerStatefulWidget {
  const SimulatorPage({super.key, required this.bannerId});

  final String bannerId;

  @override
  ConsumerState<SimulatorPage> createState() => _SimulatorPageState();
}

class _SimulatorPageState extends ConsumerState<SimulatorPage> {
  late final TextEditingController pity5Controller;
  late final TextEditingController pity4Controller;
  bool guaranteedFeatured5 = false;
  List<PullResult> latestBatch = const [];

  @override
  void initState() {
    super.initState();
    pity5Controller = TextEditingController(text: '0');
    pity4Controller = TextEditingController(text: '0');
  }

  @override
  void dispose() {
    pity5Controller.dispose();
    pity4Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = ref.watch(selectedBannerProvider(widget.bannerId));
    final feed = ref.watch(bannerFeedControllerProvider).valueOrNull;
    if (banner == null) {
      return const Scaffold(body: Center(child: Text('找不到卡池資料')));
    }
    final sessionKey = banner.simulationSessionKey;
    final state = ref.watch(simulatorControllerProvider(sessionKey));
    final notifier = ref.read(simulatorControllerProvider(sessionKey).notifier);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('模擬喚取'),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xFF20DAD0), Color(0xFF0A1421), Colors.black],
            radius: 1.15,
            center: Alignment(0.38, -0.22),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            child: Column(
              children: [
                _GameTopBar(
                  versionLabel: banner.name,
                  primaryCount: state.totalPulls,
                  secondaryCount: state.history
                      .where((e) => e.rarity == 5)
                      .length,
                  onSettings: () => context.push('/settings'),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (feed != null) ...[
                        SizedBox(
                          width: 196,
                          child: _BannerSelectorRail(
                            banners: feed.banners,
                            selectedBannerId: banner.bannerId,
                            onSelected: (selected) {
                              context.go('/simulator/${selected.bannerId}');
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      Expanded(
                        flex: 7,
                        child: _SimulatorStage(
                          banner: banner,
                          latestBatch: latestBatch,
                          onSinglePull: () async {
                            final batch = notifier.singlePull(banner);
                            setState(() {
                              latestBatch = batch.results;
                            });
                            if (!context.mounted) return;
                            await showSummonShowcase(
                              context,
                              banner: banner,
                              results: batch.results,
                            );
                          },
                          onTenPull: () async {
                            final batch = notifier.tenPull(banner);
                            setState(() {
                              latestBatch = batch.results;
                            });
                            if (!context.mounted) return;
                            await showSummonShowcase(
                              context,
                              banner: banner,
                              results: batch.results,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 360,
                        child: _SimulatorControlPanel(
                          pity5Controller: pity5Controller,
                          pity4Controller: pity4Controller,
                          guaranteedFeatured5: guaranteedFeatured5,
                          onGuaranteeChanged: (value) {
                            setState(() {
                              guaranteedFeatured5 = value;
                            });
                          },
                          onApply: () {
                            notifier.updateInputs(
                              pity5: int.tryParse(pity5Controller.text) ?? 0,
                              pity4: int.tryParse(pity4Controller.text) ?? 0,
                              guaranteedFeatured5: guaranteedFeatured5,
                            );
                          },
                          state: state,
                          latestBatch: latestBatch,
                          onReset: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('重置模擬'),
                                content: const Text('只會清除目前卡池的抽卡紀錄。'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('取消'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    child: const Text('重置'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed ?? false) {
                              notifier.reset();
                              setState(() {
                                latestBatch = const [];
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EvaluatorPage extends ConsumerStatefulWidget {
  const EvaluatorPage({super.key, required this.bannerId});

  final String bannerId;

  @override
  ConsumerState<EvaluatorPage> createState() => _EvaluatorPageState();
}

class _EvaluatorPageState extends ConsumerState<EvaluatorPage> {
  final astriteController = TextEditingController(text: '16000');
  final tidesController = TextEditingController(text: '10');
  final directPullsController = TextEditingController(text: '0');
  final pity5Controller = TextEditingController(text: '0');
  final pity4Controller = TextEditingController(text: '0');
  late final FocusNode astriteFocusNode;
  late final FocusNode tidesFocusNode;
  late final FocusNode directPullsFocusNode;
  late final FocusNode pity5FocusNode;
  late final FocusNode pity4FocusNode;
  bool guaranteedFeatured5 = false;
  GoalType goalType = GoalType.oneFeaturedCharacter;
  String? activeFieldExplanation;

  @override
  void initState() {
    super.initState();
    astriteFocusNode = FocusNode();
    tidesFocusNode = FocusNode();
    directPullsFocusNode = FocusNode();
    pity5FocusNode = FocusNode();
    pity4FocusNode = FocusNode();

    _bindExplanation(astriteFocusNode, '星聲會自動以 160 星聲 = 1 抽換算，適合輸入你目前總存量。');
    _bindExplanation(tidesFocusNode, '輸入你已持有、可直接用在目前卡池的喚取海潮數量。');
    _bindExplanation(directPullsFocusNode, '如果你還有活動券、補償或打算額外投入的抽數，可以填在這裡。');
    _bindExplanation(pity5FocusNode, '填入你距離下次 5★ 已經累積了幾抽，評估器會從這個保底進度開始模擬。');
    _bindExplanation(pity4FocusNode, '填入目前 4★ 保底累積抽數，用來更貼近你的當前帳號狀態。');
  }

  void _bindExplanation(FocusNode focusNode, String explanation) {
    focusNode.addListener(() {
      if (!mounted) {
        return;
      }
      if (focusNode.hasFocus) {
        setState(() => activeFieldExplanation = explanation);
        return;
      }

      if (!astriteFocusNode.hasFocus &&
          !tidesFocusNode.hasFocus &&
          !directPullsFocusNode.hasFocus &&
          !pity5FocusNode.hasFocus &&
          !pity4FocusNode.hasFocus) {
        setState(() => activeFieldExplanation = null);
      }
    });
  }

  @override
  void dispose() {
    astriteController.dispose();
    tidesController.dispose();
    directPullsController.dispose();
    pity5Controller.dispose();
    pity4Controller.dispose();
    astriteFocusNode.dispose();
    tidesFocusNode.dispose();
    directPullsFocusNode.dispose();
    pity5FocusNode.dispose();
    pity4FocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = ref.watch(selectedBannerProvider(widget.bannerId));
    if (banner == null) {
      return const Scaffold(body: Center(child: Text('找不到卡池資料')));
    }
    final state = ref.watch(evaluatorControllerProvider);
    final notifier = ref.read(evaluatorControllerProvider.notifier);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        appBar: AppBar(title: const Text('風險評估')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _SectionCard(
              title: '資源輸入',
              child: Column(
                children: [
                  TextField(
                    controller: astriteController,
                    focusNode: astriteFocusNode,
                    decoration: const InputDecoration(labelText: '星聲'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: tidesController,
                    focusNode: tidesFocusNode,
                    decoration: const InputDecoration(labelText: '對應喚取海潮'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: directPullsController,
                    focusNode: directPullsFocusNode,
                    decoration: const InputDecoration(labelText: '額外可用抽數'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: pity5Controller,
                    focusNode: pity5FocusNode,
                    decoration: const InputDecoration(labelText: '目前 5★ 保底'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: pity4Controller,
                    focusNode: pity4FocusNode,
                    decoration: const InputDecoration(labelText: '目前 4★ 保底'),
                    keyboardType: TextInputType.number,
                  ),
                  if (activeFieldExplanation != null) ...[
                    const SizedBox(height: 12),
                    _FieldExplanationCard(text: activeFieldExplanation!),
                  ],
                  const SizedBox(height: 10),
                  DropdownButtonFormField<GoalType>(
                    initialValue: goalType,
                    items: GoalType.values
                        .map(
                          (goal) => DropdownMenuItem(
                            value: goal,
                            child: Text(_goalLabel(goal)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => goalType = value);
                      }
                    },
                  ),
                  SwitchListTile(
                    value: guaranteedFeatured5,
                    onChanged: (value) =>
                        setState(() => guaranteedFeatured5 = value),
                    title: const Text('下次 5★ 必中當期 UP'),
                  ),
                  SegmentedButton<SimulationMode>(
                    segments: const [
                      ButtonSegment(
                        value: SimulationMode.quick,
                        label: Text('快速'),
                      ),
                      ButtonSegment(
                        value: SimulationMode.normal,
                        label: Text('標準'),
                      ),
                    ],
                    selected: {state.mode},
                    onSelectionChanged: (selection) {
                      notifier.setMode(selection.first);
                    },
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: state.isRunning
                        ? null
                        : () => notifier.evaluate(
                            banner: banner,
                            resourceInput: ResourceInput(
                              astrite:
                                  int.tryParse(astriteController.text) ?? 0,
                              tides: int.tryParse(tidesController.text) ?? 0,
                              directPulls:
                                  int.tryParse(directPullsController.text) ?? 0,
                            ),
                            goalConfig: GoalConfig(type: goalType),
                            pity5: int.tryParse(pity5Controller.text) ?? 0,
                            pity4: int.tryParse(pity4Controller.text) ?? 0,
                            guaranteedFeatured5: guaranteedFeatured5,
                          ),
                    child: Text(state.isRunning ? '計算中...' : '開始評估'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (state.result != null) ...[
              _SectionCard(
                title: '結果摘要',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _KVLine('成功率', formatPercent(state.result!.successRate)),
                    _KVLine(
                      '平均所需抽數',
                      state.result!.averagePullsNeeded.toStringAsFixed(1),
                    ),
                    _KVLine('中位數抽數', '${state.result!.medianPullsNeeded}'),
                    _KVLine('P90 抽數', '${state.result!.p90PullsNeeded}'),
                    _KVLine('建議', state.result!.recommendation),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: '成功分布',
                child: SizedBox(
                  height: 220,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceBetween,
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(),
                        rightTitles: const AxisTitles(),
                        leftTitles: const AxisTitles(),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              return Text('${(value.toInt() + 1) * 10}%');
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: state.result!.distribution.buckets
                          .asMap()
                          .entries
                          .map((entry) {
                            return BarChartGroupData(
                              x: entry.key,
                              barRods: [
                                BarChartRodData(
                                  toY: entry.value.toDouble(),
                                  color: AppTheme.cyan,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ],
                            );
                          })
                          .toList(),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class LuckTestPage extends ConsumerWidget {
  const LuckTestPage({super.key, required this.bannerId});

  final String bannerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banner = ref.watch(selectedBannerProvider(bannerId));
    if (banner == null) {
      return const Scaffold(body: Center(child: Text('找不到卡池資料')));
    }
    final forecast = ref.watch(luckForecastEngineProvider).run(banner);

    return Scaffold(
      appBar: AppBar(title: const Text('今日歐氣測試')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _SectionCard(
            title: banner.name,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  forecast.grade,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: AppTheme.gold,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(forecast.verdict, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text('成功率樣本：${formatPercent(forecast.successRate)}'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => (context as Element).markNeedsBuild(),
                  child: const Text('重測一次'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(bannerFeedControllerProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('設定 / Debug')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SectionCard(
            title: '資料來源',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _KVLine('版本', feed?.versionLabel ?? '-'),
                _KVLine('來源', feed?.source ?? '-'),
                _KVLine('狀態', feed?.sourceStatus.name ?? '-'),
                _KVLine(
                  '更新時間',
                  feed == null ? '-' : formatDateTime(feed.fetchedAt),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    ref
                        .read(bannerFeedControllerProvider.notifier)
                        .refreshFeed();
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text('已觸發刷新')));
                  },
                  child: const Text('Refresh Banner Data'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GameTopBar extends StatelessWidget {
  const _GameTopBar({
    required this.versionLabel,
    required this.primaryCount,
    required this.secondaryCount,
    required this.onSettings,
  });

  final String versionLabel;
  final int primaryCount;
  final int secondaryCount;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            versionLabel,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ),
        _ResourceCapsule(icon: Icons.auto_awesome, value: '$primaryCount'),
        const SizedBox(width: 10),
        _ResourceCapsule(icon: Icons.stars_rounded, value: '$secondaryCount'),
        const SizedBox(width: 10),
        IconButton(
          onPressed: onSettings,
          icon: const Icon(Icons.tune),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.08),
          ),
        ),
      ],
    );
  }
}

class _ResourceCapsule extends StatelessWidget {
  const _ResourceCapsule({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.38),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.gold),
          const SizedBox(width: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _BannerSelectorRail extends StatelessWidget {
  const _BannerSelectorRail({
    required this.banners,
    required this.selectedBannerId,
    required this.onSelected,
  });

  final List<Banner> banners;
  final String selectedBannerId;
  final ValueChanged<Banner> onSelected;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        for (var index = 0; index < banners.length; index++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: index == banners.length - 1 ? 0 : 12,
              ),
              child: _SelectorCard(
                banner: banners[index],
                selected: banners[index].bannerId == selectedBannerId,
                onTap: () => onSelected(banners[index]),
              ),
            ),
          ),
      ],
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: content,
    );
  }
}

class _SelectorCard extends StatelessWidget {
  const _SelectorCard({
    required this.banner,
    required this.selected,
    required this.onTap,
  });

  final Banner banner;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final item = banner.featuredFiveStars.first;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.cyan.withValues(alpha: 0.22)
              : Colors.black.withValues(alpha: 0.26),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? AppTheme.cyan.withValues(alpha: 0.85)
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          children: [
            SizedBox(width: 62, child: _BannerArtCard(item: item)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _bannerTypeLabel(banner.bannerType),
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    banner.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Color(0xB3000000),
                          blurRadius: 12,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameRuleText extends StatelessWidget {
  const _GameRuleText({required this.banner});

  final Banner banner;

  @override
  Widget build(BuildContext context) {
    final remaining = banner.endAt.difference(DateTime.now()).inDays;
    return Text(
      '剩餘時間：約 ${remaining.clamp(0, 999)} 天\n每10次喚取必得4星或以上內容\n至多${banner.pityRules.hardPity5}次喚取必得5星內容',
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        height: 1.5,
        fontWeight: FontWeight.w700,
        color: Colors.white.withValues(alpha: 0.95),
        shadows: [
          Shadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}

class _FullBleedBannerBackground extends StatelessWidget {
  const _FullBleedBannerBackground({required this.item, required this.title});

  final FeaturedItem item;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      item.resolvedCardAssetPath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              colors: [Color(0xFF2FE1D4), Color(0xFF132433), Color(0xFF05070A)],
              radius: 1.0,
              center: Alignment(0.45, -0.18),
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OverlayActionBar extends StatelessWidget {
  const _OverlayActionBar({
    required this.primaryLabel,
    required this.primaryCount,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.secondaryCount,
    required this.onSecondary,
  });

  final String primaryLabel;
  final String primaryCount;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final String secondaryCount;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        final actions = compact
            ? Column(
                children: [
                  _GameActionButton(
                    label: primaryLabel,
                    count: primaryCount,
                    onTap: onPrimary,
                  ),
                  const SizedBox(height: 10),
                  _GameActionButton(
                    label: secondaryLabel,
                    count: secondaryCount,
                    emphasized: true,
                    onTap: onSecondary,
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: _GameActionButton(
                      label: primaryLabel,
                      count: primaryCount,
                      onTap: onPrimary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GameActionButton(
                      label: secondaryLabel,
                      count: secondaryCount,
                      emphasized: true,
                      onTap: onSecondary,
                    ),
                  ),
                ],
              );

        return actions;
      },
    );
  }
}

class _GameActionButton extends StatelessWidget {
  const _GameActionButton({
    required this.label,
    required this.count,
    required this.onTap,
    this.emphasized = false,
  });

  final String label;
  final String count;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: LinearGradient(
            colors: emphasized
                ? [const Color(0xFFF4F1E5), const Color(0xFFD9D5C7)]
                : [const Color(0xFFF9F9F7), const Color(0xFFE3E3DD)],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                emphasized ? Icons.auto_awesome : Icons.star_outline_rounded,
                color: const Color(0xFF926A27),
                size: 15,
              ),
              const SizedBox(width: 5),
              Text(
                count,
                style: const TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundHudButton extends StatelessWidget {
  const _RoundHudButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.badge,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Ink(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFF4F1E5), Color(0xFFD8D2BF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: Icon(icon, color: const Color(0xFF27231A), size: 22),
                ),
                if (badge != null)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151515),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Text(
                        badge!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SimulatorStage extends StatelessWidget {
  const _SimulatorStage({
    required this.banner,
    required this.latestBatch,
    required this.onSinglePull,
    required this.onTenPull,
  });

  final Banner banner;
  final List<PullResult> latestBatch;
  final Future<void> Function() onSinglePull;
  final Future<void> Function() onTenPull;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              children: [
                Positioned.fill(
                  child: _FullBleedBannerBackground(
                    item: banner.featuredFiveStars.first,
                    title: banner.name,
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          AppTheme.cyan.withValues(alpha: 0.18),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.55),
                        ],
                        radius: 0.95,
                        center: const Alignment(0.45, -0.12),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 26,
                  top: 26,
                  child: SizedBox(
                    width: 330,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          banner.bannerType == BannerType.limitedWeapon
                              ? '武器活動喚取'
                              : '角色活動喚取',
                          style: const TextStyle(
                            color: Color(0xFFE6C671),
                            fontWeight: FontWeight.w700,
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          banner.name,
                          style: Theme.of(context).textTheme.displaySmall
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                height: 1.08,
                              ),
                        ),
                        const SizedBox(height: 14),
                        _GameRuleText(banner: banner),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 26,
                  right: 26,
                  bottom: 22,
                  child: _OverlayActionBar(
                    primaryLabel: '喚取1次',
                    primaryCount: 'x1',
                    onPrimary: onSinglePull,
                    secondaryLabel: '喚取10次',
                    secondaryCount: 'x10',
                    onSecondary: onTenPull,
                  ),
                ),
              ],
            ),
          ),
          if (latestBatch.isNotEmpty) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                '最新獲得',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: latestBatch
                    .map((result) => _PullResultTile(result: result))
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SimulatorControlPanel extends StatelessWidget {
  const _SimulatorControlPanel({
    required this.pity5Controller,
    required this.pity4Controller,
    required this.guaranteedFeatured5,
    required this.onGuaranteeChanged,
    required this.onApply,
    required this.state,
    required this.latestBatch,
    required this.onReset,
  });

  final TextEditingController pity5Controller;
  final TextEditingController pity4Controller;
  final bool guaranteedFeatured5;
  final ValueChanged<bool> onGuaranteeChanged;
  final VoidCallback onApply;
  final SessionBannerState state;
  final List<PullResult> latestBatch;
  final Future<void> Function() onReset;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _FrostPanel(
          title: '帳號狀態',
          child: Column(
            children: [
              TextField(
                controller: pity5Controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: '目前 5★ 保底'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: pity4Controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: '目前 4★ 保底'),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: guaranteedFeatured5,
                onChanged: onGuaranteeChanged,
                title: const Text('下次 5★ 必中當期 UP'),
              ),
              const SizedBox(height: 10),
              FilledButton.tonal(onPressed: onApply, child: const Text('套用狀態')),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _FrostPanel(
          title: '目前進度',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _KVLine('總抽數', '${state.totalPulls}'),
              _KVLine('5★ 保底', '${state.pity5}'),
              _KVLine('4★ 保底', '${state.pity4}'),
              _KVLine('大保底', state.guaranteedFeatured5 ? '是' : '否'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _FrostPanel(
          title: '歷史紀錄',
          child: Column(
            children: [
              ...state.history.reversed.take(10).map((result) {
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(result.itemName),
                  subtitle: Text('第 ${result.pullIndex} 抽'),
                  trailing: Text('${result.rarity}★'),
                );
              }),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: onReset, child: const Text('重置當前卡池')),
            ],
          ),
        ),
      ],
    );
  }
}

class _FrostPanel extends StatelessWidget {
  const _FrostPanel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.34),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _FieldExplanationCard extends StatelessWidget {
  const _FieldExplanationCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.cyan.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.info_outline, size: 18, color: AppTheme.cyan),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.92),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PullResultTile extends StatelessWidget {
  const _PullResultTile({required this.result});

  final PullResult result;

  @override
  Widget build(BuildContext context) {
    final color = switch (result.rarity) {
      5 => AppTheme.gold,
      4 => AppTheme.cyan,
      _ => Colors.white70,
    };

    return Container(
      width: 110,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${result.rarity}★',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(result.itemName, maxLines: 3, overflow: TextOverflow.ellipsis),
          if (result.wasFeatured) ...[
            const SizedBox(height: 6),
            Text(
              result.wasGuaranteed ? 'UP / 保底' : 'UP',
              style: TextStyle(color: color, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _FeaturedItemRow extends StatelessWidget {
  const _FeaturedItemRow({required this.item});

  final FeaturedItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 92, child: _BannerArtCard(item: item)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.resolvedName,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text('${item.rarity}★ ${_itemTypeLabel(item.itemType)}'),
              if (item.element != null || item.weaponClass != null) ...[
                const SizedBox(height: 4),
                Text(
                  item.element ?? item.weaponClass!,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BannerArtCard extends StatelessWidget {
  const _BannerArtCard({required this.item});

  final FeaturedItem item;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset(
          item.resolvedIconAssetPath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    (item.rarity == 5 ? AppTheme.gold : AppTheme.cyan)
                        .withValues(alpha: 0.22),
                    AppTheme.surfaceAlt,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    item.itemType == ItemType.character
                        ? Icons.person
                        : Icons.construction,
                    color: item.rarity == 5 ? AppTheme.gold : AppTheme.cyan,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.resolvedName,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _KVLine extends StatelessWidget {
  const _KVLine(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.white70)),
          ),
          Text(value),
        ],
      ),
    );
  }
}

String _bannerTypeLabel(BannerType type) {
  return switch (type) {
    BannerType.limitedCharacter => '限定角色',
    BannerType.limitedWeapon => '限定武器',
    BannerType.standardCharacter => '常駐角色',
    BannerType.standardWeapon => '常駐武器',
    BannerType.novice => '新手池',
  };
}

String _goalLabel(GoalType goal) {
  return switch (goal) {
    GoalType.oneFeaturedCharacter => '1 隻當期角色',
    GoalType.nCopiesCharacter => '多命座角色',
    GoalType.signatureWeapon => '1 把專武',
    GoalType.characterAndWeapon => '角色 + 專武',
  };
}

String _itemTypeLabel(ItemType type) {
  return switch (type) {
    ItemType.character => '角色',
    ItemType.weapon => '武器',
  };
}
