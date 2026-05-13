import 'package:flutter/material.dart';

class SubscoreRow extends StatelessWidget {
  const SubscoreRow({
    super.key,
    required this.label,
    required this.score,
    required this.icon,
    this.color = const Color(0xFF6B63E8),
  });

  final String label;
  final int score;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final v = (score.clamp(0, 100)) / 100.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color.withOpacity(0.9)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Color(0xFF3A355F),
                  ),
                ),
              ),
              Text(
                '$score',
                style: TextStyle(fontWeight: FontWeight.w700, color: color, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: v),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFE8E4FF),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
