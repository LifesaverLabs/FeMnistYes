// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:steadyyes/cubit/retention_management/retention_management_state.dart';

class RetentionSliderWidget extends StatefulWidget {
  const RetentionSliderWidget({
    required this.currentPeriod,
    required this.onPeriodChanged,
    super.key,
    this.enabled = true,
    this.showImpactVisualization = false,
    this.showDescription = false,
    this.customLabels,
    this.onWarningRequired,
  });
  final RetentionPeriod? currentPeriod;
  final void Function(RetentionPeriod) onPeriodChanged;
  final bool enabled;
  final bool showImpactVisualization;
  final bool showDescription;
  final Map<RetentionPeriod, String>? customLabels;
  final VoidCallback? onWarningRequired;

  @override
  State<RetentionSliderWidget> createState() => _RetentionSliderWidgetState();
}

class _RetentionSliderWidgetState extends State<RetentionSliderWidget> {
  late double _sliderValue;
  late RetentionPeriod _currentPeriod;

  static const List<RetentionPeriod> _periods = RetentionPeriod.values;

  @override
  void initState() {
    super.initState();
    _currentPeriod = widget.currentPeriod ?? RetentionPeriod.sixMonths;
    _sliderValue = _periods.indexOf(_currentPeriod).toDouble();
  }

  @override
  void didUpdateWidget(final RetentionSliderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentPeriod != oldWidget.currentPeriod) {
      _currentPeriod = widget.currentPeriod ?? RetentionPeriod.sixMonths;
      _sliderValue = _periods.indexOf(_currentPeriod).toDouble();
    }
  }

  String _getPeriodLabel(final RetentionPeriod period) {
    if (widget.customLabels?.containsKey(period) ?? false) {
      return widget.customLabels![period]!;
    }

    switch (period) {
      case RetentionPeriod.afterReading:
        return 'Delete after reading';
      case RetentionPeriod.twentyFourHours:
        return '24 hours';
      case RetentionPeriod.oneWeek:
        return '1 week';
      case RetentionPeriod.oneMonth:
        return '1 month';
      case RetentionPeriod.threeMonths:
        return '3 months';
      case RetentionPeriod.sixMonths:
        return '6 months';
      case RetentionPeriod.twelveMonths:
        return '12 months';
      case RetentionPeriod.indefinite:
        return 'Keep forever';
    }
  }

  Color _getRiskColor(final RetentionPeriod period) {
    switch (period) {
      case RetentionPeriod.afterReading:
      case RetentionPeriod.twentyFourHours:
        return Colors.red;
      case RetentionPeriod.oneWeek:
        return Colors.orange;
      case RetentionPeriod.oneMonth:
      case RetentionPeriod.threeMonths:
      case RetentionPeriod.sixMonths:
        return Colors.green;
      case RetentionPeriod.twelveMonths:
        return Colors.orange;
      case RetentionPeriod.indefinite:
        return Colors.red;
    }
  }

  IconData _getRiskIcon(final RetentionPeriod period) {
    switch (period) {
      case RetentionPeriod.afterReading:
      case RetentionPeriod.twentyFourHours:
      case RetentionPeriod.indefinite:
        return Icons.warning;
      case RetentionPeriod.oneWeek:
      case RetentionPeriod.twelveMonths:
        return Icons.info;
      case RetentionPeriod.oneMonth:
      case RetentionPeriod.threeMonths:
      case RetentionPeriod.sixMonths:
        return Icons.check_circle;
    }
  }

  String _getRiskLabel(final RetentionPeriod period) {
    switch (period) {
      case RetentionPeriod.afterReading:
      case RetentionPeriod.twentyFourHours:
        return 'High Privacy Risk';
      case RetentionPeriod.oneWeek:
        return 'Limited Insights';
      case RetentionPeriod.oneMonth:
      case RetentionPeriod.threeMonths:
      case RetentionPeriod.sixMonths:
        return 'Balanced';
      case RetentionPeriod.twelveMonths:
        return 'Extended Storage';
      case RetentionPeriod.indefinite:
        return 'High Privacy Risk';
    }
  }

  List<String> _getAvailableInsights(final RetentionPeriod period) {
    switch (period) {
      case RetentionPeriod.afterReading:
        return ['Basic session review only'];
      case RetentionPeriod.twentyFourHours:
        return ['Individual session scores'];
      case RetentionPeriod.oneWeek:
        return ['Weekly patterns', 'Short-term trends'];
      case RetentionPeriod.oneMonth:
        return ['Weekly patterns', 'Monthly trends', 'Improvement tracking'];
      case RetentionPeriod.threeMonths:
        return [
          'Monthly trends',
          'Relationship patterns',
          'Quarterly analysis',
        ];
      case RetentionPeriod.sixMonths:
        return [
          'Semi-annual reports',
          'Long-term relationship health',
          'Seasonal patterns',
        ];
      case RetentionPeriod.twelveMonths:
        return [
          'Annual analysis',
          'Year-over-year comparisons',
          'Long-term growth',
        ];
      case RetentionPeriod.indefinite:
        return [
          'All historical data',
          'Complete pattern analysis',
          'Lifetime insights',
        ];
    }
  }

  void _handleSliderChange(final double value) {
    if (!widget.enabled) {
      return;
    }

    setState(() {
      _sliderValue = value;
      _currentPeriod = _periods[value.round()];
    });

    final newPeriod = _periods[value.round()];

    // Check if warning is needed
    if (widget.onWarningRequired != null &&
        (newPeriod == RetentionPeriod.afterReading ||
            newPeriod == RetentionPeriod.twentyFourHours ||
            newPeriod == RetentionPeriod.indefinite)) {
      widget.onWarningRequired!();
    }

    widget.onPeriodChanged(newPeriod);
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final riskColor = _getRiskColor(_currentPeriod);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Current selection display
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: riskColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: riskColor.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(_getRiskIcon(_currentPeriod), color: riskColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getPeriodLabel(_currentPeriod),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: riskColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getRiskLabel(_currentPeriod),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: riskColor.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Slider
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: riskColor,
            inactiveTrackColor: riskColor.withValues(alpha: 0.3),
            thumbColor: riskColor,
            overlayColor: riskColor.withValues(alpha: 0.2),
            valueIndicatorTextStyle: const TextStyle(color: Colors.white),
            showValueIndicator: ShowValueIndicator.always,
          ),
          child: Slider(
            value: _sliderValue,
            max: (_periods.length - 1).toDouble(),
            divisions: _periods.length - 1,
            label: _getPeriodLabel(_currentPeriod),
            onChanged: widget.enabled ? _handleSliderChange : null,
          ),
        ),

        // Period labels
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _getPeriodLabel(_periods.first),
                style: theme.textTheme.bodySmall,
              ),
              Text(
                _getPeriodLabel(_periods.last),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),

        // Description
        if (widget.showDescription) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _getDescription(_currentPeriod),
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],

        // Impact visualization
        if (widget.showImpactVisualization) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available Insights',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ..._getAvailableInsights(_currentPeriod).map(
                  (final insight) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            insight,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _getDescription(final RetentionPeriod period) {
    switch (period) {
      case RetentionPeriod.afterReading:
        return 'Your data will be deleted immediately after you view the session summary';
      case RetentionPeriod.twentyFourHours:
        return 'Your data will be automatically deleted after 24 hours';
      case RetentionPeriod.oneWeek:
        return 'Your data will be automatically deleted after 1 week';
      case RetentionPeriod.oneMonth:
        return 'Your data will be automatically deleted after 1 month';
      case RetentionPeriod.threeMonths:
        return 'Your data will be automatically deleted after 3 months';
      case RetentionPeriod.sixMonths:
        return 'Your data will be automatically deleted after 6 months';
      case RetentionPeriod.twelveMonths:
        return 'Your data will be automatically deleted after 12 months';
      case RetentionPeriod.indefinite:
        return 'Your data will be kept indefinitely until you manually delete it';
    }
  }
}
