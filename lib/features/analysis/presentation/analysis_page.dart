import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart' hide Banner;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/utils/formatters.dart';
import '../../banners/domain/banner_models.dart';
import '../../banners/presentation/banner_feed_controller.dart';
import '../../simulator/presentation/simulator_controller.dart';
import '../domain/analysis_models.dart';
import 'analysis_controller.dart';

class AnalysisPage extends ConsumerStatefulWidget {
  const AnalysisPage({
    super.key,
    required this.bannerId,
    this.initialTab = AnalysisTab.history,
  });

  final String bannerId;
  final AnalysisTab initialTab;

  @override
  ConsumerState<AnalysisPage> createState() => _AnalysisPageState();
}

class _AnalysisPageState extends ConsumerState<AnalysisPage> {
  late AnalysisTab currentTab;
  bool seeded = false;

  @override
  void initState() {
    super.initState();
    currentTab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final banner = ref.watch(selectedBannerProvider(widget.bannerId));
    final feed = ref.watch(bannerFeedControllerProvider).valueOrNull;
    if (banner == null) {
      return const Scaffold(body: Center(child: Text('找不到卡池資料')));
    }
    final sessionState = ref.watch(
      simulatorControllerProvider(banner.simulationSessionKey),
    );
    final formState = ref.watch(analysisFormControllerProvider(banner));
    final formNotifier = ref.read(
      analysisFormControllerProvider(banner).notifier,
    );
    if (!seeded) {
      seeded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        formNotifier.syncFromSession(sessionState);
      });
    }

    final historyAnalysis = ref.watch(
      pullHistoryAnalysisProvider((
        banner: banner,
        sessionState: sessionState,
        target: formState.target,
        monteCarloResult: formState.result.value,
      )),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('抽卡分析'),
        actions: [
          if (feed != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: banner.bannerId,
                    onChanged: (value) {
                      if (value != null) {
                        context.go('/analysis/$value');
                      }
                    },
                    items: feed.banners
                        .map(
                          (entry) => DropdownMenuItem(
                            value: entry.bannerId,
                            child: Text(entry.name),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<AnalysisTab>(
            segments: const [
              ButtonSegment(
                value: AnalysisTab.history,
                label: Text('歷史分析'),
                icon: Icon(Icons.history),
              ),
              ButtonSegment(
                value: AnalysisTab.monteCarlo,
                label: Text('Monte Carlo'),
                icon: Icon(Icons.analytics_outlined),
              ),
            ],
            selected: {currentTab},
            onSelectionChanged: (selection) {
              setState(() {
                currentTab = selection.first;
              });
            },
          ),
          const SizedBox(height: 18),
          if (currentTab == AnalysisTab.history) ...[
            _HistorySection(
              banner: banner,
              analysis: historyAnalysis,
              target: formState.target,
              onTargetEnabledChanged: formNotifier.setTargetEnabled,
              onTargetTypeChanged: formNotifier.setTargetType,
              onTargetCopiesChanged: formNotifier.setTargetCopies,
            ),
          ] else ...[
            _MonteCarloSection(
              banner: banner,
              formState: formState,
              onAvailablePullsChanged: formNotifier.setAvailablePulls,
              onPity5Changed: formNotifier.setPity5,
              onPity4Changed: formNotifier.setPity4,
              onGuaranteedChanged: formNotifier.setGuaranteedFeatured5,
              onTargetTypeChanged: formNotifier.setTargetType,
              onTargetEnabledChanged: formNotifier.setTargetEnabled,
              onTargetCopiesChanged: formNotifier.setTargetCopies,
              onModeChanged: formNotifier.setMode,
              onCustomTrialCountChanged: formNotifier.setCustomTrialCount,
              onRun: () => formNotifier.runMonteCarlo(banner),
            ),
          ],
        ],
      ),
    );
  }
}

class _HistorySection extends StatelessWidget {
  const _HistorySection({
    required this.banner,
    required this.analysis,
    required this.target,
    required this.onTargetEnabledChanged,
    required this.onTargetTypeChanged,
    required this.onTargetCopiesChanged,
  });

  final Banner banner;
  final PullHistoryAnalysis analysis;
  final AnalysisTargetConfig target;
  final ValueChanged<bool> onTargetEnabledChanged;
  final ValueChanged<AnalysisTargetType> onTargetTypeChanged;
  final ValueChanged<int> onTargetCopiesChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SectionCard(
          title: '基礎統計',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _MetricCard('總抽數', '${analysis.basicStats.totalPulls}'),
              _MetricCard('5★ 數量', '${analysis.basicStats.fiveStarCount}'),
              _MetricCard('4★ 數量', '${analysis.basicStats.fourStarCount}'),
              _MetricCard(
                '平均每 5★ 抽數',
                _formatDouble(analysis.basicStats.averagePullsPerFiveStar),
              ),
              _MetricCard(
                '平均每 4★ 抽數',
                _formatDouble(analysis.basicStats.averagePullsPerFourStar),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: '保底 / 歐非分析',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _MetricCard(
                    '最早 5★',
                    _formatInt(analysis.pityStats.earliestFiveStarPity),
                  ),
                  _MetricCard(
                    '最近 5★',
                    _formatInt(analysis.pityStats.latestFiveStarPity),
                  ),
                  _MetricCard(
                    '平均 5★ 保底',
                    _formatDouble(analysis.pityStats.averageFiveStarPity),
                  ),
                  _MetricCard(
                    '限定 5★',
                    '${analysis.fiftyFiftyStats.featuredFiveStarCount}',
                  ),
                  _MetricCard(
                    '常駐 5★',
                    '${analysis.fiftyFiftyStats.offBannerFiveStarCount}',
                  ),
                  _MetricCard('贏 50/50', '${analysis.fiftyFiftyStats.wins}'),
                  _MetricCard('歪掉次數', '${analysis.fiftyFiftyStats.losses}'),
                  _MetricCard(
                    '50/50 勝率',
                    analysis.fiftyFiftyStats.winRate == null
                        ? '-'
                        : formatPercent(analysis.fiftyFiftyStats.winRate!),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                analysis.currentGuaranteeSummary,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: '幸運評級',
          child: Row(
            children: [
              Container(
                width: 120,
                height: 120,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.gold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppTheme.gold.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  analysis.luckReport.grade,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: AppTheme.gold,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      analysis.luckReport.verdict,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    if (analysis.fiftyFiftyStats.offBannerFiveStarCount > 0)
                      Text(
                        '本期共歪了 ${analysis.fiftyFiftyStats.offBannerFiveStarCount} 次常駐 5★',
                        style: const TextStyle(
                          color: Color(0xFFFFB86C),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    if (analysis.fiftyFiftyStats.offBannerFiveStarCount > 0)
                      const SizedBox(height: 8),
                    Text('評分：${analysis.luckReport.score.toStringAsFixed(1)}'),
                    const SizedBox(height: 8),
                    Text('卡池：${banner.name}'),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: '目標效率',
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: target.enabled,
                onChanged: onTargetEnabledChanged,
                title: const Text('啟用目標效率分析'),
              ),
              if (target.enabled) ...[
                DropdownButtonFormField<AnalysisTargetType>(
                  initialValue: target.type,
                  onChanged: (value) {
                    if (value != null) {
                      onTargetTypeChanged(value);
                    }
                  },
                  items: AnalysisTargetType.values
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry,
                          child: Text(_targetLabel(entry)),
                        ),
                      )
                      .toList(),
                ),
                if (target.type == AnalysisTargetType.featuredCharacterXN) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: target.copies,
                    onChanged: (value) {
                      if (value != null) {
                        onTargetCopiesChanged(value);
                      }
                    },
                    items: List.generate(
                      6,
                      (index) => DropdownMenuItem(
                        value: index + 1,
                        child: Text('目標 ${index + 1} 隻'),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                _MetricLine(
                  '是否達標',
                  analysis.goalEfficiency?.targetReached == true
                      ? '已達成'
                      : '尚未達成',
                ),
                _MetricLine(
                  '達標耗抽',
                  _formatInt(analysis.goalEfficiency?.pullsSpentToReachTarget),
                ),
                _MetricLine(
                  '最佳樣本耗抽',
                  _formatInt(analysis.goalEfficiency?.bestSampleCost),
                ),
                _MetricLine(
                  '最差樣本耗抽',
                  _formatInt(analysis.goalEfficiency?.worstSampleCost),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: '最近紀錄',
          child: Column(
            children: analysis.recentPulls
                .map(
                  (pull) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(pull.itemName),
                    subtitle: Text('第 ${pull.pullIndex} 抽'),
                    trailing: Text('${pull.rarity}★'),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _MonteCarloSection extends StatelessWidget {
  const _MonteCarloSection({
    required this.banner,
    required this.formState,
    required this.onAvailablePullsChanged,
    required this.onPity5Changed,
    required this.onPity4Changed,
    required this.onGuaranteedChanged,
    required this.onTargetTypeChanged,
    required this.onTargetEnabledChanged,
    required this.onTargetCopiesChanged,
    required this.onModeChanged,
    required this.onCustomTrialCountChanged,
    required this.onRun,
  });

  final Banner banner;
  final AnalysisFormState formState;
  final ValueChanged<int> onAvailablePullsChanged;
  final ValueChanged<int> onPity5Changed;
  final ValueChanged<int> onPity4Changed;
  final ValueChanged<bool> onGuaranteedChanged;
  final ValueChanged<AnalysisTargetType> onTargetTypeChanged;
  final ValueChanged<bool> onTargetEnabledChanged;
  final ValueChanged<int> onTargetCopiesChanged;
  final ValueChanged<MonteCarloMode> onModeChanged;
  final ValueChanged<int?> onCustomTrialCountChanged;
  final Future<void> Function() onRun;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SectionCard(
          title: 'Monte Carlo 輸入',
          child: Column(
            children: [
              _NumberField(
                label: '可用抽數',
                initialValue: '${formState.availablePulls}',
                onChanged: (value) =>
                    onAvailablePullsChanged(int.tryParse(value) ?? 0),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _NumberField(
                      label: '目前 5★ 保底',
                      initialValue: '${formState.pity5}',
                      onChanged: (value) =>
                          onPity5Changed(int.tryParse(value) ?? 0),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _NumberField(
                      label: '目前 4★ 保底',
                      initialValue: '${formState.pity4}',
                      onChanged: (value) =>
                          onPity4Changed(int.tryParse(value) ?? 0),
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: formState.guaranteedFeatured5,
                onChanged: onGuaranteedChanged,
                title: const Text('下次 5★ 必中當期 UP'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: formState.target.enabled,
                onChanged: onTargetEnabledChanged,
                title: const Text('啟用目標'),
              ),
              DropdownButtonFormField<AnalysisTargetType>(
                initialValue: formState.target.type,
                onChanged: (value) {
                  if (value != null) {
                    onTargetTypeChanged(value);
                  }
                },
                items: AnalysisTargetType.values
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry,
                        child: Text(_targetLabel(entry)),
                      ),
                    )
                    .toList(),
              ),
              if (formState.target.type ==
                  AnalysisTargetType.featuredCharacterXN) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: formState.target.copies,
                  onChanged: (value) {
                    if (value != null) {
                      onTargetCopiesChanged(value);
                    }
                  },
                  items: List.generate(
                    6,
                    (index) => DropdownMenuItem(
                      value: index + 1,
                      child: Text('${index + 1} 隻'),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              SegmentedButton<MonteCarloMode>(
                segments: const [
                  ButtonSegment(value: MonteCarloMode.quick, label: Text('快速')),
                  ButtonSegment(
                    value: MonteCarloMode.normal,
                    label: Text('標準'),
                  ),
                  ButtonSegment(value: MonteCarloMode.debug, label: Text('除錯')),
                ],
                selected: {formState.mode},
                onSelectionChanged: (selection) =>
                    onModeChanged(selection.first),
              ),
              if (formState.mode == MonteCarloMode.debug) ...[
                const SizedBox(height: 12),
                _NumberField(
                  label: '自訂試驗次數',
                  initialValue: '${formState.customTrialCount ?? 5000}',
                  onChanged: (value) =>
                      onCustomTrialCountChanged(int.tryParse(value)),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: formState.result.isLoading ? null : onRun,
                  child: Text(
                    formState.result.isLoading ? '計算中...' : '執行 Monte Carlo',
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        formState.result.when(
          data: (result) {
            if (result == null) {
              return const _SectionCard(title: '結果', child: Text('尚未執行模擬。'));
            }
            return Column(
              children: [
                _SectionCard(
                  title: '風險摘要',
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _MetricCard(
                        '成功率',
                        formatPercent(result.successProbability),
                      ),
                      _MetricCard(
                        '平均所需抽數',
                        result.averagePullsNeeded?.toStringAsFixed(1) ?? '-',
                      ),
                      _MetricCard('中位數', _formatInt(result.percentiles.median)),
                      _MetricCard('P80', _formatInt(result.percentiles.p80)),
                      _MetricCard('P90', _formatInt(result.percentiles.p90)),
                      _MetricCard('最小抽數', _formatInt(result.minimumPulls)),
                      _MetricCard('最大抽數', _formatInt(result.maximumPulls)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: result.recommendation.label,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(result.recommendation.description),
                      const SizedBox(height: 12),
                      Text('最常見區間：${result.mostCommonBucket?.label ?? '-'}'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: '成功分布',
                  child: SizedBox(
                    height: 240,
                    child: BarChart(
                      BarChartData(
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(),
                          rightTitles: const AxisTitles(),
                          leftTitles: const AxisTitles(),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 34,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < 0 ||
                                    index >= result.buckets.length) {
                                  return const SizedBox.shrink();
                                }
                                return Text(
                                  result.buckets[index].label,
                                  style: const TextStyle(fontSize: 10),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: result.buckets
                            .asMap()
                            .entries
                            .map(
                              (entry) => BarChartGroupData(
                                x: entry.key,
                                barRods: [
                                  BarChartRodData(
                                    toY: entry.value.count.toDouble(),
                                    color: AppTheme.cyan,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const _SectionCard(
            title: '結果',
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) =>
              _SectionCard(title: '結果', child: Text('模擬失敗：$error')),
        ),
      ],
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
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTheme.surfaceAlt,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white60)),
              const SizedBox(height: 10),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricLine extends StatelessWidget {
  const _MetricLine(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.initialValue,
    required this.onChanged,
  });

  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.number,
      onChanged: onChanged,
    );
  }
}

String _formatDouble(double? value) =>
    value == null ? '-' : value.toStringAsFixed(1);

String _formatInt(int? value) => value == null ? '-' : '$value';

String _targetLabel(AnalysisTargetType targetType) {
  return switch (targetType) {
    AnalysisTargetType.featuredCharacterX1 => '當期角色 x1',
    AnalysisTargetType.featuredCharacterXN => '當期角色 xN',
    AnalysisTargetType.signatureWeaponX1 => '專武 x1',
    AnalysisTargetType.characterAndWeaponCombo => '角色 + 武器',
  };
}
