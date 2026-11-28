// Importation des traductions FR/AR
import '../l10n/app_localizations.dart';

// Vérifier qu'un champ obligatoire est renseigné
String? requis(String? value, {AppLocalizations? l10n}) {
  // Vérifier si la valeur est nulle ou vide
  if (value == null || value.trim().isEmpty) {
    // Message traduit ou français par défaut
    return l10n?.requiredField ?? 'Obligatoire';
  }

  // La saisie est valide
  return null;
}

// Vérifier le format du numéro de téléphone
String? telephone(String? value, {AppLocalizations? l10n}) {
  // Vérifier que le champ est renseigné
  final erreur = requis(value, l10n: l10n);

  if (erreur != null) {
    return erreur;
  }

  // Expression régulière du cours
  final regex = RegExp(r'^\+?[0-9 ]{8,15}$');

  // Vérifier le format du numéro
  if (!regex.hasMatch(value!.trim())) {
    return l10n?.invalidPhone ?? 'Numéro invalide';
  }

  // Le numéro est valide
  return null;
}
