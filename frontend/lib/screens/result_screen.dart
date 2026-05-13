import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets/budget_chart_section.dart';
import '../widgets/culture_alerts_section.dart';
import '../widgets/diary_story_card.dart';
import '../widgets/era_score_ring.dart';
import '../widgets/first_week_checklist_section.dart';
import '../widgets/glass_panel.dart';
import '../widgets/section_card.dart';
import '../widgets/strengths_challenges_block.dart';
import '../widgets/subscore_row.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result});

  final SimulationResponse result;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('EraLens report'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF5B4DFF),
              Color(0xFF3D7CFF),
              Color(0xFFFF7B6B),
            ],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      if (result.warning != null && result.warning!.trim().isNotEmpty)
                        _warningBanner(result.warning!),
                      const SizedBox(height: 8),
                      _headerChips(),
                      const SizedBox(height: 16),
                      GlassPanel(
                        child: _scoreBlock(),
                      ),
                      const SizedBox(height: 14),
                      GlassPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'City snapshot',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                                color: Color(0xFF2E2654),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              result.citySnapshot,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                color: Color(0xFF3A355F),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      GlassPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.pie_chart_outline, color: Colors.indigo.shade400),
                                const SizedBox(width: 8),
                                const Text(
                                  'Smart budget view',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 17,
                                    color: Color(0xFF2E2654),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              result.budgetBreakdown,
                              style: const TextStyle(fontSize: 14, height: 1.4, color: Color(0xFF3A355F)),
                            ),
                            const SizedBox(height: 16),
                            BudgetChartSection(result: result),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (result.dailyLifeScenario.trim().isNotEmpty)
                        DiaryStoryCard(text: result.dailyLifeScenario),
                      if (result.dailyLifeScenario.trim().isNotEmpty) const SizedBox(height: 14),
                      if (result.cultureShockAlerts.isNotEmpty)
                        GlassPanel(
                          child: CultureAlertsSection(alerts: result.cultureShockAlerts),
                        ),
                      if (result.cultureShockAlerts.isNotEmpty) const SizedBox(height: 14),
                      GlassPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Cultural adaptation',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: Color(0xFF2E2654),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              result.cultureShock,
                              style: const TextStyle(fontSize: 14, height: 1.45, color: Color(0xFF3A355F)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SectionCard(emoji: '🚋', title: 'Transportation', content: result.transportation),
                      SectionCard(emoji: '🎉', title: 'Social life', content: result.socialLife),
                      SectionCard(emoji: '🛡️', title: 'Safety & practical', content: result.safetyTips),
                      const SizedBox(height: 14),
                      GlassPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'First week plan',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: Color(0xFF2E2654),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              result.firstWeekPlan,
                              style: const TextStyle(fontSize: 14, height: 1.45, color: Color(0xFF3A355F)),
                            ),
                            const SizedBox(height: 18),
                            FirstWeekChecklistSection(items: result.firstWeekChecklist),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _warningBanner(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFC77A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.cloud_off_outlined, color: Color(0xFFB8860B)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFF6B4A00), height: 1.35, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerChips() {
    return Row(
      children: [
        Chip(
          avatar: const Icon(Icons.auto_awesome, size: 16, color: Color(0xFF6B63E8)),
          label: Text(result.source == 'ai' ? 'Live AI' : 'Curated mode'),
          backgroundColor: Colors.white.withOpacity(0.9),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Erasmus relocation simulator',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: Colors.white.withOpacity(0.92),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _scoreBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Era score system',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Color(0xFF2E2654)),
        ),
        const SizedBox(height: 4),
        Text(
          result.eraScoreReason,
          style: TextStyle(fontSize: 14, height: 1.35, color: Colors.indigo.shade900),
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EraScoreRing(score: result.eraScore),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SubscoreRow(
                    label: 'Affordability',
                    score: result.affordabilityScore,
                    icon: Icons.savings_outlined,
                    color: const Color(0xFF6B63E8),
                  ),
                  SubscoreRow(
                    label: 'Social life',
                    score: result.socialLifeScore,
                    icon: Icons.groups_2_outlined,
                    color: const Color(0xFF4F8CFF),
                  ),
                  SubscoreRow(
                    label: 'Safety',
                    score: result.safetyScore,
                    icon: Icons.health_and_safety_outlined,
                    color: const Color(0xFF43A88A),
                  ),
                  SubscoreRow(
                    label: 'Transportation',
                    score: result.transportationScore,
                    icon: Icons.directions_transit,
                    color: const Color(0xFFFF8A65),
                  ),
                  SubscoreRow(
                    label: 'Student-friendly',
                    score: result.studentFriendlinessScore,
                    icon: Icons.school_outlined,
                    color: const Color(0xFFAB7CFF),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          result.scoreExplanation,
          style: const TextStyle(fontSize: 14, height: 1.45, color: Color(0xFF3A355F)),
        ),
        const SizedBox(height: 16),
        StrengthsChallengesBlock(
          strengths: result.strengths,
          challenges: result.possibleChallenges,
        ),
      ],
    );
  }
}
