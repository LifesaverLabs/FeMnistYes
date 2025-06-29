// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:math' as math;

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:steadyyes/database/drift_database.dart';
import 'package:steadyyes/utilities/scores.dart';

/// Line chart showing score trends over time
class ScoreTrendChart extends StatelessWidget {
  const ScoreTrendChart({
    required this.sessions,
    super.key,
    this.title = 'Score Trend',
    this.showAverage = true,
  });
  final List<ConsentSession> sessions;
  final String title;
  final bool showAverage;

  @override
  Widget build(final BuildContext context) {
    if (sessions.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    // Sort sessions by date
    final sortedSessions = List<ConsentSession>.from(sessions)
      ..sort((final a, final b) => a.startTime.compareTo(b.startTime));

    final spots = sortedSessions
        .asMap()
        .entries
        .map(
          (final entry) => FlSpot(
            entry.key.toDouble(),
            entry.value.sessionFinalScore.toDouble(),
          ),
        )
        .toList();

    final averageScore =
        sortedSessions
            .map((final s) => s.sessionFinalScore)
            .reduce((final a, final b) => a + b) /
        sortedSessions.length;

    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: 20,
                  getDrawingHorizontalLine: (final value) => FlLine(
                    color: Theme.of(
                      context,
                    ).dividerColor.withValues(alpha: 0.3),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: 20,
                      getTitlesWidget: (final value, final meta) => Text(
                        value.toInt().toString(),
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (final value, final meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < sortedSessions.length) {
                          if (index % math.max(1, sortedSessions.length ~/ 4) ==
                              0) {
                            return Text(
                              DateFormat.MMMd().format(
                                sortedSessions[index].startTime,
                              ),
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                minX: 0,
                maxX: (sortedSessions.length - 1).toDouble(),
                minY: 100,
                maxY: 200,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: Theme.of(context).colorScheme.primary,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      getDotPainter:
                          (
                            final spot,
                            final percent,
                            final barData,
                            final index,
                          ) => FlDotCirclePainter(
                            radius: 4,
                            color: _getScoreColor(spot.y.toInt()),
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.1),
                    ),
                  ),
                  if (showAverage)
                    LineChartBarData(
                      spots: [
                        FlSpot(0, averageScore),
                        FlSpot(
                          (sortedSessions.length - 1).toDouble(),
                          averageScore,
                        ),
                      ],
                      color: Colors.orange,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      dashArray: [5, 5],
                    ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (final touchedSpots) => touchedSpots.map((
                      final spot,
                    ) {
                      final index = spot.x.toInt();
                      if (index >= 0 && index < sortedSessions.length) {
                        final session = sortedSessions[index];
                        return LineTooltipItem(
                          '${getLetterGrade(spot.y.toInt())} (${spot.y.toInt()})\n${DateFormat.MMMd().format(session.startTime)}',
                          TextStyle(
                            color: _getScoreColor(spot.y.toInt()),
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }
                      return null;
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
          if (showAverage)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 20,
                    height: 2,
                    color: Colors.orange,
                    margin: const EdgeInsets.only(right: 8),
                  ),
                  Text(
                    'Average: ${getLetterGrade(averageScore.round())} (${averageScore.round()})',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Color _getScoreColor(final int score) {
    if (score >= 180) {
      return Colors.green;
    }
    if (score >= 160) {
      return Colors.blue;
    }
    if (score >= 140) {
      return Colors.orange;
    }
    return Colors.red;
  }
}

/// Pie chart showing distribution of consent modes
class ConsentModeDistributionChart extends StatelessWidget {
  const ConsentModeDistributionChart({
    required this.sessions,
    super.key,
    this.title = 'Consent Mode Distribution',
  });
  final List<ConsentSession> sessions;
  final String title;

  @override
  Widget build(final BuildContext context) {
    if (sessions.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    // Count sessions by mode
    final modeCounts = <String, int>{};
    for (final session in sessions) {
      modeCounts[session.consentMode] =
          (modeCounts[session.consentMode] ?? 0) + 1;
    }

    final total = sessions.length;
    final sections = modeCounts.entries.map((final entry) {
      final percentage = (entry.value / total * 100).round();
      return PieChartSectionData(
        color: _getModeColor(entry.key),
        value: entry.value.toDouble(),
        title: '$percentage%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: PieChart(
                    PieChartData(
                      sections: sections,
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      pieTouchData: PieTouchData(
                        touchCallback:
                            (final FlTouchEvent event, final pieTouchResponse) {
                              // Handle touch if needed
                            },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: modeCounts.entries
                        .map(
                          (final entry) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: _getModeColor(entry.key),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.key,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                      Text(
                                        '${entry.value} sessions',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.color
                                                  ?.withValues(alpha: 0.7),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getModeColor(final String mode) {
    switch (mode) {
      case 'Fast Bystander':
        return Colors.orange;
      case 'Complete Consent':
        return Colors.blue;
      case 'Healthy Consent':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}

/// Bar chart showing safeword usage over time
class SafewordUsageChart extends StatelessWidget {
  const SafewordUsageChart({
    required this.monthlyData,
    super.key,
    this.title = 'Safeword Usage Trends',
  });
  final Map<String, Map<String, int>> monthlyData; // month -> type -> count
  final String title;

  @override
  Widget build(final BuildContext context) {
    if (monthlyData.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    final months = monthlyData.keys.toList()..sort();
    final maxY = monthlyData.values
        .map(
          (final data) =>
              data.values.fold(0, (final sum, final count) => sum + count),
        )
        .reduce(math.max)
        .toDouble();

    final barGroups = months.asMap().entries.map((final entry) {
      final monthData = monthlyData[entry.value] ?? {};
      final positive = monthData['positive']?.toDouble() ?? 0;
      final yellow = monthData['yellow']?.toDouble() ?? 0;
      final red = monthData['red']?.toDouble() ?? 0;

      return BarChartGroupData(
        x: entry.key,
        barRods: [
          BarChartRodData(
            toY: positive + yellow + red,
            width: 20,
            rodStackItems: [
              BarChartRodStackItem(0, positive, Colors.green),
              BarChartRodStackItem(positive, positive + yellow, Colors.orange),
              BarChartRodStackItem(
                positive + yellow,
                positive + yellow + red,
                Colors.red,
              ),
            ],
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    }).toList();

    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('Positive', Colors.green),
              const SizedBox(width: 16),
              _buildLegendItem('Yellow', Colors.orange),
              const SizedBox(width: 16),
              _buildLegendItem('Red', Colors.red),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: BarChart(
              BarChartData(
                barGroups: barGroups,
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (final value, final meta) => Text(
                        value.toInt().toString(),
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (final value, final meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < months.length) {
                          return Text(
                            months[index],
                            style: const TextStyle(fontSize: 10),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: math.max(1, maxY / 5),
                ),
                maxY: maxY * 1.1, // Add some padding
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem:
                        (
                          final group,
                          final groupIndex,
                          final rod,
                          final rodIndex,
                        ) {
                          final month = months[group.x];
                          final data = monthlyData[month] ?? {};
                          return BarTooltipItem(
                            '$month\nPositive: ${data['positive'] ?? 0}\nYellow: ${data['yellow'] ?? 0}\nRed: ${data['red'] ?? 0}',
                            const TextStyle(color: Colors.white),
                          );
                        },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(final String label, final Color color) => Row(
    children: [
      Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );
}

/// Heatmap showing session frequency by time of day and day of week
class TimeOfDayHeatmap extends StatelessWidget {
  const TimeOfDayHeatmap({
    required this.sessions,
    super.key,
    this.title = 'Session Activity Heatmap',
  });
  final List<ConsentSession> sessions;
  final String title;

  @override
  Widget build(final BuildContext context) {
    // Create 7x24 grid (days x hours)
    final heatmapData = List.generate(7, (_) => List.generate(24, (_) => 0));

    // Populate data
    for (final session in sessions) {
      final dayOfWeek = (session.startTime.weekday - 1) % 7; // 0-6
      final hour = session.startTime.hour; // 0-23
      heatmapData[dayOfWeek][hour]++;
    }

    // Find max value for color scaling
    final maxValue = heatmapData
        .expand((final row) => row)
        .reduce(math.max)
        .toDouble();

    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              children: [
                // Day labels
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: dayNames
                      .map(
                        (final day) => SizedBox(
                          height: 20,
                          child: Text(
                            day,
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(width: 8),
                // Heatmap grid
                Expanded(
                  child: Column(
                    children: [
                      // Hour labels
                      Row(
                        children: List.generate(24, (final hour) {
                          if (hour % 6 == 0) {
                            return Expanded(
                              flex: 6,
                              child: Text(
                                '${hour}h',
                                style: const TextStyle(fontSize: 10),
                                textAlign: TextAlign.center,
                              ),
                            );
                          }
                          return const Spacer();
                        }),
                      ),
                      const SizedBox(height: 4),
                      // Heatmap cells
                      Expanded(
                        child: Column(
                          children: List.generate(
                            7,
                            (final day) => Expanded(
                              child: Row(
                                children: List.generate(24, (final hour) {
                                  final value = heatmapData[day][hour];
                                  final intensity = maxValue > 0
                                      ? value / maxValue
                                      : 0.0;

                                  return Expanded(
                                    child: Container(
                                      margin: const EdgeInsets.all(1),
                                      decoration: BoxDecoration(
                                        color: _getHeatmapColor(intensity),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                      child: value > 0
                                          ? Center(
                                              child: Text(
                                                value.toString(),
                                                style: TextStyle(
                                                  fontSize: 8,
                                                  color: intensity > 0.5
                                                      ? Colors.white
                                                      : Colors.black,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getHeatmapColor(final double intensity) {
    if (intensity == 0) {
      return Colors.grey.shade200;
    }
    if (intensity < 0.25) {
      return Colors.blue.shade200;
    }
    if (intensity < 0.5) {
      return Colors.blue.shade400;
    }
    if (intensity < 0.75) {
      return Colors.orange.shade400;
    }
    return Colors.red.shade400;
  }
}

/// Card showing improvement metrics
class ImprovementMetricsCard extends StatelessWidget {
  const ImprovementMetricsCard({
    required this.sessions,
    super.key,
    this.title = 'Improvement Metrics',
  });
  final List<ConsentSession> sessions;
  final String title;

  @override
  Widget build(final BuildContext context) {
    if (sessions.length < 2) {
      return const Center(child: Text('Not enough data for trends'));
    }

    // Sort by date
    final sortedSessions = List<ConsentSession>.from(sessions)
      ..sort((final a, final b) => a.startTime.compareTo(b.startTime));

    // Calculate metrics
    final firstScore = sortedSessions.first.sessionFinalScore;
    final lastScore = sortedSessions.last.sessionFinalScore;
    final improvement = lastScore - firstScore;
    final improvementPercent = (improvement / firstScore * 100).round();

    // Calculate trend (positive sessions percentage)
    final recentSessions = sortedSessions.length > 5
        ? sortedSessions.sublist(sortedSessions.length - 5)
        : sortedSessions;

    final positiveCount = recentSessions
        .where((final s) => s.sessionFinalScore >= 160)
        .length;
    final positivePercent = (positiveCount / recentSessions.length * 100)
        .round();

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MetricItem(
                    icon: improvement >= 0
                        ? Icons.trending_up
                        : Icons.trending_down,
                    label: 'Overall Change',
                    value: '${improvement >= 0 ? '+' : ''}$improvement',
                    subtitle: '$improvementPercent%',
                    color: improvement >= 0 ? Colors.green : Colors.red,
                  ),
                ),
                Expanded(
                  child: _MetricItem(
                    icon: Icons.grade,
                    label: 'Current Level',
                    value: getLetterGrade(lastScore),
                    subtitle: lastScore.toString(),
                    color: _getScoreColor(lastScore),
                  ),
                ),
                Expanded(
                  child: _MetricItem(
                    icon: Icons.thumb_up,
                    label: 'Positive Sessions',
                    value: '$positivePercent%',
                    subtitle: 'Last 5',
                    color: positivePercent >= 80 ? Colors.green : Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getScoreColor(final int score) {
    if (score >= 180) {
      return Colors.green;
    }
    if (score >= 160) {
      return Colors.blue;
    }
    if (score >= 140) {
      return Colors.orange;
    }
    return Colors.red;
  }
}

/// Individual metric display widget
class _MetricItem extends StatelessWidget {
  const _MetricItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
  });
  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color color;

  @override
  Widget build(final BuildContext context) => Column(
    children: [
      Icon(icon, size: 32, color: color),
      const SizedBox(height: 8),
      Text(
        value,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
      Text(
        label,
        style: Theme.of(context).textTheme.bodySmall,
        textAlign: TextAlign.center,
      ),
      if (subtitle.isNotEmpty)
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(
              context,
            ).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
          ),
        ),
    ],
  );
}
