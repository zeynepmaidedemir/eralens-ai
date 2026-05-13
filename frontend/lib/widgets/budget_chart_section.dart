import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models.dart';

class BudgetChartSection extends StatelessWidget {
  const BudgetChartSection({super.key, required this.result});

  final SimulationResponse result;

  @override
  Widget build(BuildContext context) {
    final parts = [
      _Part('Rent', result.budgetRentEstimateEur, const Color(0xFF7C6CF9)),
      _Part('Food', result.budgetFoodEstimateEur, const Color(0xFF4F9FFF)),
      _Part('Transit', result.budgetTransportEstimateEur, const Color(0xFF5ED4C8)),
      _Part('Social', result.budgetSocialEstimateEur, const Color(0xFFFF9F6B)),
      _Part('Buffer', result.budgetEmergencyEstimateEur, const Color(0xFFB794F6)),
    ];
    final total = parts.fold<int>(0, (a, b) => a + b.value);
    if (total <= 0) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Monthly split (EUR)',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF2E2654)),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 48,
              sections: parts.map((p) {
                return PieChartSectionData(
                  value: p.value.toDouble(),
                  title: '${((p.value / total) * 100).round()}%',
                  radius: 52,
                  titleStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  color: p.color,
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: parts
              .map(
                (p) => Chip(
                  avatar: CircleAvatar(backgroundColor: p.color, radius: 6),
                  label: Text('${p.label}: ${p.value} €'),
                  backgroundColor: Colors.white.withOpacity(0.85),
                  side: BorderSide(color: Colors.black.withOpacity(0.06)),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _Part {
  _Part(this.label, this.value, this.color);

  final String label;
  final int value;
  final Color color;
}
