
// Fonction permettant de vérifier qu'un champ obligatoire
// n'est pas vide
String? requis(String? value) {
  // Vérifier si la valeur est null ou vide
  if (value == null || value.trim().isEmpty) {
    return 'Obligatoire';
  }

  // null signifie que la saisie est valide
  return null;
}

// Fonction permettant de valider un numéro de téléphone
String? telephone(String? value) {
  // Vérifier d'abord que le champ est renseigné
  final erreur = requis(value);

  if (erreur != null) {
    return erreur;
  }

  // Expression régulière autorisant les chiffres,
  // les espaces et un signe + facultatif au début
  final regex = RegExp(r'^\+?[0-9 ]{8,15}$');

  // Vérifier que le numéro respecte le format attendu
  if (!regex.hasMatch(value!.trim())) {
    return 'Numéro invalide';
  }

  // Le numéro est valide selon le format du cours
  return null;
}
