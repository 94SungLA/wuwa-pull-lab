import 'dart:math' as math;

import 'analysis_models.dart';

double? averageInt(Iterable<int> values) {
  final list = values.toList(growable: false);
  if (list.isEmpty) {
    return null;
  }
  return list.reduce((a, b) => a + b) / list.length;
}

int? percentileInt(List<int> sortedValues, double percentile) {
  if (sortedValues.isEmpty) {
    return null;
  }
  final rank = ((sortedValues.length - 1) * percentile).round().clamp(
    0,
    sortedValues.length - 1,
  );
  return sortedValues[rank];
}

PercentileStats buildPercentileStats(List<int> values) {
  final sorted = [...values]..sort();
  return PercentileStats(
    median: percentileInt(sorted, 0.5),
    p80: percentileInt(sorted, 0.8),
    p90: percentileInt(sorted, 0.9),
  );
}

List<DistributionBucket> buildPullBuckets(
  List<int> values, {
  required int budget,
  int bucketSize = 10,
}) {
  if (budget <= 0) {
    return const [];
  }
  final bucketCount = math.max(1, (budget / bucketSize).ceil());
  final counts = List<int>.filled(bucketCount, 0);
  for (final value in values) {
    final index = ((value - 1) ~/ bucketSize).clamp(0, bucketCount - 1);
    counts[index]++;
  }

  return List.generate(bucketCount, (index) {
    final start = index * bucketSize + 1;
    final end = math.min((index + 1) * bucketSize, budget);
    return DistributionBucket(
      label: '$start-$end',
      startPull: start,
      endPull: end,
      count: counts[index],
    );
  });
}

DistributionBucket? mostCommonBucket(List<DistributionBucket> buckets) {
  if (buckets.isEmpty) {
    return null;
  }
  DistributionBucket? winner;
  for (final bucket in buckets) {
    if (winner == null || bucket.count > winner.count) {
      winner = bucket;
    }
  }
  return winner?.count == 0 ? null : winner;
}
