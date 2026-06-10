class DailySummary {
  const DailySummary({
    required this.dailyCalorieTarget,
    required this.dailyProteinTarget,
    required this.totalCaloriesConsumed,
    required this.totalProteinConsumed,
    required this.remainingCalories,
    required this.remainingProtein,
  });

  final double dailyCalorieTarget;
  final double dailyProteinTarget;
  final double totalCaloriesConsumed;
  final double totalProteinConsumed;
  final double remainingCalories;
  final double remainingProtein;

  factory DailySummary.fromJson(Map<String, dynamic> json) {
    return DailySummary(
      dailyCalorieTarget: _toDouble(json['daily_calorie_target']),
      dailyProteinTarget: _toDouble(json['daily_protein_target']),
      totalCaloriesConsumed: _toDouble(json['total_calories_consumed']),
      totalProteinConsumed: _toDouble(json['total_protein_consumed']),
      remainingCalories: _toDouble(json['remaining_calories']),
      remainingProtein: _toDouble(json['remaining_protein']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
