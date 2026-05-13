import 'package:flutter/material.dart';

class StrengthsChallengesBlock extends StatelessWidget {
  const StrengthsChallengesBlock({
    super.key,
    required this.strengths,
    required this.challenges,
  });

  final List<String> strengths;
  final List<String> challenges;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 520;
        final child = wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _MiniCard(title: 'Strengths', icon: Icons.bolt, items: strengths, tone: const Color(0xFF2E7D32))),
                  const SizedBox(width: 12),
                  Expanded(child: _MiniCard(title: 'Watch-outs', icon: Icons.flag_outlined, items: challenges, tone: const Color(0xFFC62828))),
                ],
              )
            : Column(
                children: [
                  _MiniCard(title: 'Strengths', icon: Icons.bolt, items: strengths, tone: const Color(0xFF2E7D32)),
                  const SizedBox(height: 12),
                  _MiniCard(title: 'Watch-outs', icon: Icons.flag_outlined, items: challenges, tone: const Color(0xFFC62828)),
                ],
              );
        return child;
      },
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.title,
    required this.icon,
    required this.items,
    required this.tone,
  });

  final String title;
  final IconData icon;
  final List<String> items;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tone.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: tone),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(fontWeight: FontWeight.w800, color: tone, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...items.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: TextStyle(color: tone, fontWeight: FontWeight.w800)),
                  Expanded(
                    child: Text(s, style: const TextStyle(fontSize: 13, height: 1.35, color: Color(0xFF3A355F))),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
