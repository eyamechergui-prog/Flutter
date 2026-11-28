// Importation des composants Flutter
import 'package:flutter/material.dart';

// Importation de Provider
import 'package:provider/provider.dart';

// Importation du gestionnaire de langue
import '../providers/locale_provider.dart';

// Bouton permettant de changer la langue de l'application
class LanguageButton extends StatelessWidget {
  // Couleur personnalisable du bouton
  final Color color;

  // Couleur blanche par défaut
  const LanguageButton({super.key, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    // Récupérer le gestionnaire de langue
    final localeProvider = context.watch<LocaleProvider?>();

    // Vérifier la disponibilité du Provider
    if (localeProvider == null) {
      return const SizedBox.shrink();
    }

    // Vérifier si la langue actuelle est le français
    final isFrench = localeProvider.locale.languageCode == 'fr';

    return TextButton.icon(
      // Basculer entre le français et l'arabe
      onPressed: localeProvider.basculerLangue,

      // Icône de traduction
      icon: Icon(Icons.language, color: color),

      // Afficher la langue vers laquelle basculer
      label: Text(
        isFrench ? 'العربية' : 'Français',
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
