import 'dart:math' as math;

import 'package:flutter/material.dart' hide Banner;
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../app/theme.dart';
import '../../banners/domain/banner_models.dart';
import '../../simulator/domain/simulator_models.dart';

Future<void> showSummonShowcase(
  BuildContext context, {
  required Banner banner,
  required List<PullResult> results,
}) async {
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'summon_showcase',
    barrierColor: Colors.black,
    pageBuilder: (context, animation, secondaryAnimation) {
      return _SummonShowcaseDialog(banner: banner, results: results);
    },
  );
}

class _SummonShowcaseDialog extends StatefulWidget {
  const _SummonShowcaseDialog({required this.banner, required this.results});

  final Banner banner;
  final List<PullResult> results;

  @override
  State<_SummonShowcaseDialog> createState() => _SummonShowcaseDialogState();
}

class _SummonShowcaseDialogState extends State<_SummonShowcaseDialog> {
  VideoPlayerController? _controller;
  bool _isPreparing = true;
  bool _showResults = false;
  String? _missingAssetHint;

  int get _highestRarity => widget.results.fold<int>(
    3,
    (max, result) => result.rarity > max ? result.rarity : max,
  );

  @override
  void initState() {
    super.initState();
    _preparePlayback();
  }

  Future<void> _preparePlayback() async {
    final assetCandidates = _highestRarity >= 5
        ? const ['assets/animations/gacha_ing_rarity_5_fixed.mp4']
        : [
            'assets/animations/gacha_ing_rarity_4.mp4',
            'assets/animations/gacha_ing_rarity_4.webm',
          ];

    for (final assetPath in assetCandidates) {
      try {
        await rootBundle.load(assetPath);
        final controller = VideoPlayerController.asset(assetPath);
        await controller.initialize();
        controller
          ..setLooping(false)
          ..addListener(_onVideoTick);
        await controller.play();

        if (!mounted) {
          await controller.dispose();
          return;
        }

        setState(() {
          _controller = controller;
          _isPreparing = false;
          _missingAssetHint = null;
        });
        return;
      } catch (_) {
        continue;
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isPreparing = false;
      _showResults = true;
      _missingAssetHint = _highestRarity >= 5
          ? 'assets/animations/gacha_ing_rarity_5_fixed.mp4'
          : 'assets/animations/gacha_ing_rarity_4.mp4';
    });
  }

  void _onVideoTick() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }
    if (controller.value.position >= controller.value.duration &&
        !controller.value.isPlaying &&
        !_showResults) {
      setState(() {
        _showResults = true;
      });
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    controller?.removeListener(_onVideoTick);
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          child: _showResults
              ? _buildResults(context)
              : _buildPlayback(context),
        ),
      ),
    );
  }

  Widget _buildPlayback(BuildContext context) {
    final controller = _controller;

    if (_isPreparing) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller == null || !controller.value.isInitialized) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.movie_outlined, size: 64, color: Colors.white70),
              const SizedBox(height: 16),
              Text(
                '找不到可播放的抽卡影片',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 10),
              if (_missingAssetHint != null)
                Text(
                  '請放入 $_missingAssetHint',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () {
                  setState(() {
                    _showResults = true;
                  });
                },
                child: const Text('直接查看結果'),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: controller.value.size.width,
            height: controller.value.size.height,
            child: VideoPlayer(controller),
          ),
        ),
        Positioned(
          right: 20,
          top: 20,
          child: FilledButton.tonal(
            onPressed: () {
              controller.pause();
              setState(() {
                _showResults = true;
              });
            },
            child: const Text('略過'),
          ),
        ),
      ],
    );
  }

  Widget _buildResults(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            '抽取結果',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final itemCount = widget.results.length;
                final columns = itemCount == 1 ? 1 : math.min(5, itemCount);
                final rows = (itemCount / columns).ceil();
                const spacing = 14.0;
                const targetCardAspectRatio = 0.70;
                final gridHeight = constraints.maxHeight;
                final maxWidth = math.min(constraints.maxWidth, 1080.0);
                final itemHeight = (gridHeight - (rows - 1) * spacing) / rows;
                final preferredItemWidth = itemHeight * targetCardAspectRatio;
                final preferredGridWidth =
                    preferredItemWidth * columns + (columns - 1) * spacing;
                final gridWidth = math.min(maxWidth, preferredGridWidth);
                final itemWidth =
                    (gridWidth - (columns - 1) * spacing) / columns;
                final childAspectRatio = itemWidth / itemHeight;

                return Center(
                  child: SizedBox(
                    width: gridWidth,
                    height: gridHeight,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: itemCount,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: spacing,
                        crossAxisSpacing: spacing,
                        childAspectRatio: childAspectRatio,
                      ),
                      itemBuilder: (context, index) {
                        final result = widget.results[index];
                        return _ResultIconCard(
                          banner: widget.banner,
                          result: result,
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 260,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('確認'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultIconCard extends StatelessWidget {
  const _ResultIconCard({required this.banner, required this.result});

  final Banner banner;
  final PullResult result;

  @override
  Widget build(BuildContext context) {
    final color = _rarityColor(result.rarity);

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _CardArtPreview(
              assetPath: _resolveAssetPath(banner, result),
              title: result.itemName,
              rarity: result.rarity,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            result.itemName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  String _resolveAssetPath(Banner banner, PullResult result) {
    if (result.wasFeatured) {
      final item = result.rarity == 5
          ? banner.featuredFiveStars.first
          : banner.featuredFourStars.isEmpty
          ? null
          : banner.featuredFourStars.firstWhere(
              (entry) =>
                  entry.resolvedName == result.itemName ||
                  entry.name == result.itemName,
              orElse: () => banner.featuredFourStars.first,
            );
      if (item != null) {
        return item.resolvedIconAssetPath;
      }
    }
    return result.itemType == ItemType.weapon
        ? 'assets/cards/generic_weapon.png'
        : 'assets/cards/generic_character.png';
  }
}

class _CardArtPreview extends StatelessWidget {
  const _CardArtPreview({
    required this.assetPath,
    required this.title,
    required this.rarity,
  });

  final String assetPath;
  final String title;
  final int rarity;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: _rarityColor(rarity).withValues(alpha: 0.55),
              width: 1.2,
            ),
            gradient: LinearGradient(
              colors: [
                _rarityColor(rarity).withValues(alpha: 0.28),
                AppTheme.surface,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Image.asset(
            assetPath,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

Color _rarityColor(int rarity) {
  return switch (rarity) {
    5 => AppTheme.gold,
    4 => const Color(0xFFB88CFF),
    _ => const Color(0xFF68B8FF),
  };
}
