import 'package:flutter/material.dart';

/// Travel-diary style block for the immersive day simulation.
class DiaryStoryCard extends StatelessWidget {
  const DiaryStoryCard({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFFFDF8),
            const Color(0xFFFFEFE4).withOpacity(0.95),
          ],
        ),
        border: Border.all(color: const Color(0xFFFFD4BC)),
        boxShadow: [
          BoxShadow(
            color: Colors.deepOrange.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_rounded, color: Colors.deepOrange.shade400),
              const SizedBox(width: 8),
              Text(
                'A day in your Erasmus life',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: Colors.brown.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: TextStyle(
              fontSize: 15,
              height: 1.55,
              fontStyle: FontStyle.italic,
              color: Colors.brown.shade900,
            ),
          ),
        ],
      ),
    );
  }
}
