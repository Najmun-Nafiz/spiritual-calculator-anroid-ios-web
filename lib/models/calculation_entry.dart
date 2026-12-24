import 'religion_theme.dart';

/// Represents a single saved calculation in history.
class CalculationEntry {
  const CalculationEntry({
    required this.id,
    required this.expression,
    required this.result,
    required this.timestamp,
    required this.themeAtTime,
  });

  final String id;
  final String expression;
  final String result;
  final DateTime timestamp;
  final ReligionType themeAtTime;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'expression': expression,
      'result': result,
      'timestamp': timestamp.toIso8601String(),
      'themeAtTime': themeAtTime.name,
    };
  }

  factory CalculationEntry.fromJson(Map<String, dynamic> json) {
    final themeName = json['themeAtTime'] as String? ?? 'islamic';
    final matchedTheme = ReligionType.values.firstWhere(
      (e) => e.name == themeName,
      orElse: () => ReligionType.islamic,
    );
    return CalculationEntry(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      expression: json['expression'] as String? ?? '',
      result: json['result'] as String? ?? '0',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      themeAtTime: matchedTheme,
    );
  }
}
