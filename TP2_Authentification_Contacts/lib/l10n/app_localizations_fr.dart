// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Mon App d\'Authentification';

  @override
  String get login => 'Connexion';

  @override
  String get signup => 'Inscription';

  @override
  String get email => 'Adresse e-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get signupButton => 'S\'inscrire';

  @override
  String get noAccount => 'Vous n\'avez pas de compte ?';

  @override
  String get alreadyAccount => 'Vous avez déjà un compte ?';

  @override
  String get contactsTitle => 'Répertoire des contacts';

  @override
  String get searchContact => 'Rechercher un contact...';

  @override
  String contactCount(int count) {
    return 'Nombre de contacts : $count';
  }

  @override
  String get noContact => 'Aucun contact trouvé';

  @override
  String get addContact => 'Ajouter un contact';

  @override
  String get editContact => 'Modifier le contact';

  @override
  String get deleteContact => 'Supprimer le contact';

  @override
  String get contactDetails => 'Détails du contact';

  @override
  String get lastName => 'Nom';

  @override
  String get firstName => 'Prénom';

  @override
  String get phone => 'Téléphone';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get refresh => 'Actualiser';

  @override
  String get logout => 'Déconnexion';

  @override
  String get retry => 'Réessayer';

  @override
  String get requiredField => 'Champ obligatoire';

  @override
  String get invalidPhone => 'Numéro invalide';

  @override
  String get invalidEmail => 'Adresse e-mail invalide';

  @override
  String get contactAdded => 'Contact ajouté avec succès';

  @override
  String get contactUpdated => 'Contact modifié avec succès';

  @override
  String get contactDeleted => 'Contact supprimé';

  @override
  String deleteConfirmation(String name) {
    return 'Voulez-vous supprimer $name ?';
  }

  @override
  String get serverError => 'Erreur serveur';

  @override
  String get serverUnavailable => 'Serveur injoignable';

  @override
  String get timeout => 'Délai de réponse dépassé';

  @override
  String get language => 'Langue';

  @override
  String get french => 'Français';

  @override
  String get arabic => 'Arabe';

  @override
  String get error => 'Erreur';

  @override
  String get ok => 'OK';

  @override
  String get or => 'Ou';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get fillAllFields => 'Veuillez remplir tous les champs';

  @override
  String get invalidCredentials => 'Email ou mot de passe incorrect';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get back => 'Retour';

  @override
  String get passwordTooShort =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get passwordMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get emailAlreadyUsed => 'Cet email est déjà utilisé';

  @override
  String get signupSuccess => 'Inscription réussie';

  @override
  String welcomeUser(String name) {
    return 'Bienvenue $name ! Votre compte a été créé.';
  }

  @override
  String get alreadyAccountLogin => 'Déjà un compte ? Se connecter';
}
