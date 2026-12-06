/// Formats d'affichage en français (sans dépendance `intl`).
abstract final class Formatters {
  static const _months = [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];

  /// `148` → `2 h 28`, `45` → `45 min`, `120` → `2 h`.
  static String runtime(int minutes) {
    if (minutes < 60) return '$minutes min';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$h h' : '$h h ${m.toString().padLeft(2, '0')}';
  }

  /// `2010-07-16` → `16 juillet 2010` (`1er` pour le premier du mois).
  static String date(DateTime date) {
    final day = date.day == 1 ? '1er' : '${date.day}';
    return '$day ${_months[date.month - 1]} ${date.year}';
  }

  /// `8.8` → `8,8`.
  static String rating(double value) =>
      value.toStringAsFixed(1).replaceAll('.', ',');
}
