import 'package:flutter/material.dart';

class CultureAlertsSection extends StatelessWidget {
  const CultureAlertsSection({super.key, required this.alerts});

  final List<String> alerts;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.amber.shade800, size: 22),
            const SizedBox(width: 8),
            Text(
              'Culture shock alerts',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: Colors.amber.shade900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...alerts.map(
          (a) => Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E6),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFFD88A)),
            ),
            child: Text(
              a.startsWith('⚠️') ? a : '⚠️ $a',
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.35,
                color: Color(0xFF5C4A00),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
