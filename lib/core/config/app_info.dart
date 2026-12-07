/// Informations de version, injectées par l'outil Flutter à la compilation
/// depuis `version:` de pubspec.yaml (aucun plugin natif nécessaire).
abstract final class AppInfo {
  static const name = 'MovieFinder';
  static const author = 'Ibrahim Bassoum';

  static const _buildName = String.fromEnvironment('FLUTTER_BUILD_NAME');
  static const _buildNumber = String.fromEnvironment('FLUTTER_BUILD_NUMBER');

  /// `1.0.0 (1)`, ou `null` si la version n'est pas connue (tests).
  static String? get version {
    if (_buildName.isEmpty) return null;
    return _buildNumber.isEmpty ? _buildName : '$_buildName ($_buildNumber)';
  }
}
