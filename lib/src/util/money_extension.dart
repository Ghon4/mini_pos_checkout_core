/// Extension to format numbers as money strings with 2 decimal places.
extension MoneyExtension on num {
  String get asMoney => toStringAsFixed(2);
} 