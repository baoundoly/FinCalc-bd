class CalculationResult {
  const CalculationResult({required this.title, required this.values});

  final String title;
  final Map<String, double> values;

  Map<String, dynamic> toMap(String moduleId) => {
        'module': moduleId,
        'title': title,
        'values': values,
        'createdAt': DateTime.now().toIso8601String(),
      };
}
