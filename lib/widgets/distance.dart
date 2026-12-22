import 'package:flutter/material.dart';

class Distance extends StatelessWidget {
  final double distanceKm;
  final int calories;
  final int avgBpm;
  final String headline;
  final String subtitle;

  const Distance({
    super.key,
    this.distanceKm = 6.8,
    this.calories = 485,
    this.avgBpm = 114,
    this.headline = 'Distance Overview',
    this.subtitle = '6.8 km covered in selected period',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        children: [
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFF12005F),
              child: Icon(
                Icons.show_chart,
                color: Colors.white,
              ),
            ),
            title: Text(
              headline,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(subtitle),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Divider(
              color: Color.fromARGB(255, 224, 224, 224),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _SummaryStat(
                  label: 'Distance',
                  value: distanceKm.toStringAsFixed(1),
                  unit: 'km',
                ),
                _SummaryStat(
                  label: 'Calories',
                  value: '$calories',
                  unit: 'kcal',
                ),
                _SummaryStat(
                  label: 'Avg Heart Rate',
                  value: '$avgBpm',
                  unit: 'bpm',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _SummaryStat({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              unit,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
