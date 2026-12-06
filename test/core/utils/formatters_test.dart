import 'package:flutter_test/flutter_test.dart';
import 'package:movie_finder/core/utils/formatters.dart';

void main() {
  test('runtime', () {
    expect(Formatters.runtime(45), '45 min');
    expect(Formatters.runtime(60), '1 h');
    expect(Formatters.runtime(148), '2 h 28');
    expect(Formatters.runtime(65), '1 h 05');
  });

  test('date', () {
    expect(Formatters.date(DateTime(2010, 7, 16)), '16 juillet 2010');
    expect(Formatters.date(DateTime(1999, 8, 1)), '1er août 1999');
  });

  test('rating', () {
    expect(Formatters.rating(8.8), '8,8');
    expect(Formatters.rating(7), '7,0');
  });
}
