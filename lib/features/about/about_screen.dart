import 'package:material_ui/material_ui.dart';

import '../../core/config/app_info.dart';
import '../../core/theme/app_theme.dart';

/// Page « À propos » : version, sources des données, confidentialité,
/// licences.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const iconAsset = 'assets/icon/app_icon.png';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final version = AppInfo.version;

    return Scaffold(
      appBar: AppBar(title: const Text('À propos')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.asset(
                iconAsset,
                width: 96,
                height: 96,
                semanticLabel: 'Icône de ${AppInfo.name}',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppInfo.name,
            textAlign: .center,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          if (version != null) ...[
            const SizedBox(height: 4),
            Text(
              'Version $version',
              textAlign: .center,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'Recherchez des films, consultez leur fiche détaillée et gardez '
            'vos favoris à portée de main, même hors connexion.',
            textAlign: .center,
            style: textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const _Section(
            title: 'Données',
            items: [
              _Item(
                icon: Icons.movie_outlined,
                title: 'Informations sur les films',
                subtitle: 'Fournies par OMDb (The Open Movie Database).',
              ),
              _Item(
                icon: Icons.translate_rounded,
                title: 'Traduction des synopsis',
                subtitle:
                    'Traduction automatique par Google ML Kit, réalisée sur '
                    'l’appareil. Elle peut comporter des erreurs.',
              ),
            ],
          ),
          const _Section(
            title: 'Confidentialité',
            items: [
              _Item(
                icon: Icons.phone_iphone_rounded,
                title: 'Sur votre appareil',
                subtitle:
                    'Vos favoris et votre historique de recherche restent '
                    'sur ce téléphone. Les synopsis sont traduits localement, '
                    'sans envoi de texte.',
              ),
              _Item(
                icon: Icons.cloud_outlined,
                title: 'Via le serveur MovieFinder',
                subtitle:
                    'Seules vos recherches et les fiches consultées transitent '
                    'par le serveur, pour interroger OMDb.',
              ),
            ],
          ),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            icon: const Icon(Icons.description_outlined),
            label: const Text('Licences open source'),
            onPressed: () => showLicensePage(
              context: context,
              applicationName: AppInfo.name,
              applicationVersion: version,
              applicationIcon: Padding(
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(iconAsset, width: 64, height: 64),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Développé par ${AppInfo.author}',
            textAlign: .center,
            style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.items});

  final String title;
  final List<_Item> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.muted,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surfaceLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                for (final (index, item) in items.indexed) ...[
                  if (index > 0)
                    const Divider(height: 1, indent: 56, endIndent: 16),
                  item,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          Icon(icon, size: 22, color: AppColors.muted),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(title, style: textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
