/// Traductions françaises des listes fermées renvoyées par OMDb (en anglais).
abstract final class MovieLabels {
  static const _genres = {
    'Action': 'Action',
    'Adult': 'Adulte',
    'Adventure': 'Aventure',
    'Animation': 'Animation',
    'Biography': 'Biographie',
    'Comedy': 'Comédie',
    'Crime': 'Policier',
    'Documentary': 'Documentaire',
    'Drama': 'Drame',
    'Family': 'Famille',
    'Fantasy': 'Fantastique',
    'Film-Noir': 'Film noir',
    'Game-Show': 'Jeu télévisé',
    'History': 'Historique',
    'Horror': 'Horreur',
    'Music': 'Musique',
    'Musical': 'Comédie musicale',
    'Mystery': 'Mystère',
    'News': 'Actualités',
    'Reality-TV': 'Téléréalité',
    'Romance': 'Romance',
    'Sci-Fi': 'Science-fiction',
    'Short': 'Court métrage',
    'Sport': 'Sport',
    'Talk-Show': 'Talk-show',
    'Thriller': 'Thriller',
    'War': 'Guerre',
    'Western': 'Western',
  };

  /// Classifications américaines (MPA / TV) → équivalent français approximatif.
  static const _ratings = {
    'G': 'Tous publics',
    'Approved': 'Tous publics',
    'Passed': 'Tous publics',
    'TV-G': 'Tous publics',
    'TV-Y': 'Tous publics',
    'TV-Y7': 'Dès 7 ans',
    'PG': 'Accord parental',
    'TV-PG': 'Accord parental',
    'PG-13': '-13 ans',
    'TV-14': '-14 ans',
    'R': '-17 ans',
    'TV-MA': '-17 ans',
    'NC-17': '-18 ans',
    'X': '-18 ans',
  };

  static const _unrated = {'Not Rated', 'Unrated', 'N/A'};

  /// Genre en français ; inconnu → libellé d'origine.
  static String genre(String value) => _genres[value.trim()] ?? value;

  /// Classification en français ; `null` si non classé.
  static String? rating(String? value) {
    if (value == null) return null;
    final v = value.trim();
    if (v.isEmpty || _unrated.contains(v)) return null;
    return _ratings[v] ?? v;
  }
}
