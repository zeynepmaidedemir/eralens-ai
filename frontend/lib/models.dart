class SimulationRequest {
  SimulationRequest({
    required this.city,
    required this.country,
    required this.monthlyBudget,
    required this.durationMonths,
    required this.personality,
    required this.interests,
    required this.concern,
  });

  final String city;
  final String country;
  final int monthlyBudget;
  final int durationMonths;
  final String personality;
  final List<String> interests;
  final String concern;

  Map<String, dynamic> toJson() {
    return {
      'city': city,
      'country': country,
      'monthly_budget': monthlyBudget,
      'duration_months': durationMonths,
      'personality': personality,
      'interests': interests,
      'concern': concern,
    };
  }
}

List<String> _stringList(dynamic raw) {
  if (raw is! List) return const [];
  return raw.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
}

class SimulationResponse {
  SimulationResponse({
    required this.citySnapshot,
    required this.budgetBreakdown,
    required this.firstWeekPlan,
    required this.cultureShock,
    required this.transportation,
    required this.socialLife,
    required this.safetyTips,
    required this.dailyLifeScenario,
    required this.affordabilityScore,
    required this.socialLifeScore,
    required this.safetyScore,
    required this.transportationScore,
    required this.studentFriendlinessScore,
    required this.eraScore,
    required this.eraScoreReason,
    required this.scoreExplanation,
    required this.strengths,
    required this.possibleChallenges,
    required this.cultureShockAlerts,
    required this.budgetRentEstimateEur,
    required this.budgetFoodEstimateEur,
    required this.budgetTransportEstimateEur,
    required this.budgetSocialEstimateEur,
    required this.budgetEmergencyEstimateEur,
    required this.firstWeekChecklist,
    required this.source,
    this.warning,
  });

  final String citySnapshot;
  final String budgetBreakdown;
  final String firstWeekPlan;
  final String cultureShock;
  final String transportation;
  final String socialLife;
  final String safetyTips;
  final String dailyLifeScenario;

  final int affordabilityScore;
  final int socialLifeScore;
  final int safetyScore;
  final int transportationScore;
  final int studentFriendlinessScore;
  final int eraScore;
  final String eraScoreReason;
  final String scoreExplanation;
  final List<String> strengths;
  final List<String> possibleChallenges;
  final List<String> cultureShockAlerts;

  final int budgetRentEstimateEur;
  final int budgetFoodEstimateEur;
  final int budgetTransportEstimateEur;
  final int budgetSocialEstimateEur;
  final int budgetEmergencyEstimateEur;

  final List<String> firstWeekChecklist;

  final String source;
  final String? warning;

  factory SimulationResponse.fromJson(Map<String, dynamic> json) {
    return SimulationResponse(
      citySnapshot: json['city_snapshot']?.toString() ?? '',
      budgetBreakdown: json['budget_breakdown']?.toString() ?? '',
      firstWeekPlan: json['first_week_plan']?.toString() ?? '',
      cultureShock: json['culture_shock']?.toString() ?? '',
      transportation: json['transportation']?.toString() ?? '',
      socialLife: json['social_life']?.toString() ?? '',
      safetyTips: json['safety_tips']?.toString() ?? '',
      dailyLifeScenario: json['daily_life_scenario']?.toString() ?? '',
      affordabilityScore: (json['affordability_score'] as num?)?.toInt() ?? 0,
      socialLifeScore: (json['social_life_score'] as num?)?.toInt() ?? 0,
      safetyScore: (json['safety_score'] as num?)?.toInt() ?? 0,
      transportationScore: (json['transportation_score'] as num?)?.toInt() ?? 0,
      studentFriendlinessScore: (json['student_friendliness_score'] as num?)?.toInt() ?? 0,
      eraScore: (json['era_score'] as num?)?.toInt() ?? 0,
      eraScoreReason: json['era_score_reason']?.toString() ?? '',
      scoreExplanation: json['score_explanation']?.toString() ?? '',
      strengths: _stringList(json['strengths']),
      possibleChallenges: _stringList(json['possible_challenges']),
      cultureShockAlerts: _stringList(json['culture_shock_alerts']),
      budgetRentEstimateEur: (json['budget_rent_estimate_eur'] as num?)?.toInt() ?? 0,
      budgetFoodEstimateEur: (json['budget_food_estimate_eur'] as num?)?.toInt() ?? 0,
      budgetTransportEstimateEur: (json['budget_transport_estimate_eur'] as num?)?.toInt() ?? 0,
      budgetSocialEstimateEur: (json['budget_social_estimate_eur'] as num?)?.toInt() ?? 0,
      budgetEmergencyEstimateEur: (json['budget_emergency_estimate_eur'] as num?)?.toInt() ?? 0,
      firstWeekChecklist: _stringList(json['first_week_checklist']),
      source: json['source']?.toString() ?? 'mock',
      warning: json['warning']?.toString(),
    );
  }
}
