import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class WeeklySummary extends StatelessWidget {
  final int totalSteps;
  final int calories;
  final int avgBpm;
  final int totalMinutes;
  final double totalDistanceKm;
  final int workoutCount;
  final void Function(String metric)? onMetricTap;

  const WeeklySummary({
    super.key,
    required this.totalSteps,
    required this.calories,
    required this.avgBpm,
    required this.totalMinutes,
    required this.totalDistanceKm,
    required this.workoutCount,
    this.onMetricTap,
  });

  String _formatInt(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final reverseIndex = s.length - i;
      if (i > 0 && reverseIndex % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(s[i]);
    }
    return buffer.toString();
  }

  String _formatDuration(int minutes) {
    if (minutes <= 0) return '0m';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours == 0) return '${mins}m';
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  String _heartRateZone(int bpm) {
    if (bpm <= 0) return 'No data';
    if (bpm < 90) return 'Resting';
    if (bpm < 120) return 'Moderate';
    if (bpm < 145) return 'Cardio';
    return 'Peak';
  }

  @override
  Widget build(BuildContext context) {
    final formattedCalories =
        calories >= 1000 ? '${(calories / 1000).toStringAsFixed(1)}k' : '$calories';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'Steps',
                value: _formatInt(totalSteps),
                subtitle: '${totalDistanceKm.toStringAsFixed(1)} km',
                valueColor: const Color(0xFF12005F),
                trailing: const Icon(
                  Icons.directions_run_outlined,
                  color: Color(0xFF12005F),
                  size: 32,
                ),
                onTap: () => onMetricTap?.call('Steps'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryCard(
                title: 'Calories',
                value: formattedCalories,
                subtitle: 'kcal burned',
                trailing: SvgPicture.asset(
                  'assets/svg/Fire.svg',
                  fit: BoxFit.contain,
                  width: 30,
                  height: 30,
                ),
                onTap: () => onMetricTap?.call('Calories'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'Heart Rate',
                value: avgBpm > 0 ? '$avgBpm' : '--',
                subtitle: avgBpm > 0 ? 'bpm · ${_heartRateZone(avgBpm)}' : 'No data',
                trailing: SvgPicture.asset(
                  'assets/svg/Vector.svg',
                  width: 28,
                  height: 28,
                ),
                onTap: () => onMetricTap?.call('Heart Rate'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryCard(
                title: 'Workout',
                value: _formatDuration(totalMinutes),
                subtitle: '$workoutCount session${workoutCount == 1 ? '' : 's'}',
                trailing: const Icon(
                  Icons.alarm,
                  color: Color(0xFF9CC15F),
                  size: 30,
                ),
                onTap: () => onMetricTap?.call('Workout'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color? valueColor;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.trailing,
    this.valueColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 122,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.more_horiz,
                    size: 18,
                    color: Colors.black45,
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            value,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: valueColor ?? Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  trailing,
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
