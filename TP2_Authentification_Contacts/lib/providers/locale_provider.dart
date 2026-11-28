
// Importation des composants Flutter
import 'package:flutter/material.dart';

// Classe responsable de la gestion de la langue
class LocaleProvider extends ChangeNotifier {

  // Langue française par défaut
  Locale _locale = const Locale('fr');

  // Getter permettant de récupérer la langue actuelle
  Locale get locale => _locale;

  // Modifier la langue de l'application
  void changerLangue(Locale nouvelleLocale) {

    // Vérifier que la langue est prise en charge
    if (nouvelleLocale.languageCode != 'fr' &&
        nouvelleLocale.languageCode != 'ar') {
      return;
    }

    // Éviter une actualisation inutile
    if (_locale == nouvelleLocale) return;

    // Enregistrer la nouvelle langue
    _locale = nouvelleLocale;

    // Informer tous les widgets du changement
    notifyListeners();
  }

  // Basculer entre le français et l'arabe
  void basculerLangue() {

    if (_locale.languageCode == 'fr') {
      changerLangue(const Locale('ar'));
    } else {
      changerLangue(const Locale('fr'));
    }
  }
}
