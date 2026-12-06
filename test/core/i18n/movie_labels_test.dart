import 'package:flutter_test/flutter_test.dart';
import 'package:movie_finder/core/i18n/movie_labels.dart';

void main() {
  test('genres traduits, inconnus conservés', () {
    expect(MovieLabels.genre('Sci-Fi'), 'Science-fiction');
    expect(MovieLabels.genre('Crime'), 'Policier');
    expect(MovieLabels.genre(' Drama '), 'Drame');
    expect(MovieLabels.genre('Cyberpunk'), 'Cyberpunk');
  });

  test('classifications', () {
    expect(MovieLabels.rating('PG-13'), '-13 ans');
    expect(MovieLabels.rating('G'), 'Tous publics');
    expect(MovieLabels.rating('Not Rated'), isNull);
    expect(MovieLabels.rating('N/A'), isNull);
    expect(MovieLabels.rating(null), isNull);
    expect(MovieLabels.rating('M/PG'), 'M/PG');
  });
}
