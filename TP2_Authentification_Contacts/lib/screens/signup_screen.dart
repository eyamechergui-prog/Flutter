// Importation des composants Flutter
import 'package:flutter/material.dart';

// Importation du service d'authentification
import '../services/auth_service.dart';

// Importation des traductions FR/AR
import '../l10n/app_localizations.dart';

// Importation du bouton de changement de langue
import '../widgets/language_button.dart';

// ==================================================
// ÉCRAN D'INSCRIPTION
// ==================================================

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // Contrôleurs des champs du formulaire
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Gestion de la visibilité des mots de passe
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Indicateur de chargement
  bool _isLoading = false;

  // ==================================================
  // INSCRIPTION AVEC FASTAPI
  // ==================================================

  Future<void> _handleSignUp() async {
    // Récupérer les traductions
    final l10n = AppLocalizations.of(context)!;

    // Empêcher plusieurs inscriptions simultanées
    if (_isLoading) return;

    // Récupérer les valeurs saisies
    final prenom = _firstNameController.text.trim();
    final nom = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    // Vérifier les champs obligatoires
    if (prenom.isEmpty ||
        nom.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showMessage(l10n.fillAllFields);
      return;
    }

    // Vérifier le format de l'adresse email
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(email)) {
      _showMessage(l10n.invalidEmail);
      return;
    }

    // Vérifier la longueur du mot de passe
    if (password.length < 6) {
      _showMessage(l10n.passwordTooShort);
      return;
    }

    // Vérifier la confirmation du mot de passe
    if (password != confirmPassword) {
      _showMessage(l10n.passwordMismatch);
      return;
    }

    // Activer l'indicateur de chargement
    setState(() {
      _isLoading = true;
    });

    try {
      // Envoyer les informations au backend FastAPI
      // Le serveur vérifie l'email et hache le mot de passe
      await AuthService.register(
        nom: nom,
        prenom: prenom,
        email: email,
        password: password,
      );

      // Vérifier que l'écran est toujours actif
      if (!mounted) return;

      // Afficher le message de réussite
      _showSuccessDialog(prenom, nom);
    } catch (e) {
      if (!mounted) return;

      // Afficher un message d'erreur traduit
      _showMessage(_traduireErreur(e));
    } finally {
      // Désactiver l'indicateur de chargement
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ==================================================
  // TRADUCTION DES ERREURS DU BACKEND
  // ==================================================

  String _traduireErreur(Object erreur) {
    final l10n = AppLocalizations.of(context)!;

    final message = erreur.toString().toLowerCase();

    // Adresse email déjà enregistrée dans SQLite
    if (message.contains('cette adresse email existe déjà')) {
      return l10n.emailAlreadyUsed;
    }

    // Serveur FastAPI inaccessible
    if (message.contains('serveur injoignable')) {
      return l10n.serverUnavailable;
    }

    // Délai de réponse dépassé
    if (message.contains('délai de réponse dépassé')) {
      return l10n.timeout;
    }

    // Autres erreurs du serveur
    return l10n.serverError;
  }

  // ==================================================
  // MESSAGE DE RÉUSSITE
  // ==================================================

  void _showSuccessDialog(String prenom, String nom) {
    showDialog(
      context: context,
      barrierDismissible: false,

      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext)!;

        return AlertDialog(
          // Titre traduit
          title: Text(l10n.signupSuccess),

          // Message de bienvenue
          content: Text(l10n.welcomeUser('$prenom $nom')),

          actions: [
            TextButton(
              onPressed: () {
                // Fermer la boîte de dialogue
                Navigator.pop(dialogContext);

                // Rediriger vers la connexion
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              },

              child: Text(l10n.loginButton),
            ),
          ],
        );
      },
    );
  }

  // ==================================================
  // AFFICHAGE DES MESSAGES
  // ==================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ==================================================
  // INTERFACE GRAPHIQUE
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.grey[100],

      // Barre supérieure avec changement de langue
      appBar: AppBar(
        title: Text(l10n.createAccount),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: const [LanguageButton()],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            children: [
              const SizedBox(height: 20),

              // Icône d'inscription
              const Icon(Icons.person_add, size: 70, color: Colors.blue),

              const SizedBox(height: 20),

              // Titre traduit
              Text(
                l10n.signup,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),

              const SizedBox(height: 30),

              // Champ prénom
              TextField(
                controller: _firstNameController,
                enabled: !_isLoading,

                decoration: InputDecoration(
                  labelText: l10n.firstName,
                  prefixIcon: const Icon(Icons.person),
                  border: const OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),

              const SizedBox(height: 15),

              // Champ nom
              TextField(
                controller: _lastNameController,
                enabled: !_isLoading,

                decoration: InputDecoration(
                  labelText: l10n.lastName,
                  prefixIcon: const Icon(Icons.person_outline),
                  border: const OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),

              const SizedBox(height: 15),

              // Champ adresse email
              TextField(
                controller: _emailController,
                enabled: !_isLoading,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,

                decoration: InputDecoration(
                  labelText: l10n.email,
                  prefixIcon: const Icon(Icons.email),
                  border: const OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),

              const SizedBox(height: 15),

              // Champ mot de passe
              TextField(
                controller: _passwordController,
                enabled: !_isLoading,
                obscureText: _obscurePassword,

                decoration: InputDecoration(
                  labelText: l10n.password,
                  prefixIcon: const Icon(Icons.lock),
                  border: const OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,

                  // Afficher ou masquer le mot de passe
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword
                        ? l10n.showPassword
                        : l10n.hidePassword,

                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),

                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // Confirmation du mot de passe
              TextField(
                controller: _confirmPasswordController,
                enabled: !_isLoading,
                obscureText: _obscureConfirmPassword,

                decoration: InputDecoration(
                  labelText: l10n.confirmPassword,
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,

                  suffixIcon: IconButton(
                    tooltip: _obscureConfirmPassword
                        ? l10n.showPassword
                        : l10n.hidePassword,

                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),

                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Bouton d'inscription
              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  // Désactiver le bouton pendant la requête
                  onPressed: _isLoading ? null : _handleSignUp,

                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 15),

                    // Afficher le chargement ou le texte
                    child: _isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(strokeWidth: 3),
                          )
                        : Text(
                            l10n.signupButton,
                            style: const TextStyle(fontSize: 18),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Retour vers la connexion
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/login',
                          (route) => false,
                        );
                      },

                child: Text(l10n.alreadyAccountLogin),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================================================
  // LIBÉRATION DES RESSOURCES
  // ==================================================

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }
}
