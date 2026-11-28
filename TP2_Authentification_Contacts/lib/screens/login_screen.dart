// Importation des composants Flutter
import 'package:flutter/material.dart';

// Importation du service d'authentification JWT
import '../services/auth_service.dart';

// Importation du système de traduction
import '../l10n/app_localizations.dart';

// Importation du bouton de changement de langue
import '../widgets/language_button.dart';

// Écran de connexion
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Contrôleurs des champs
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Masquer le mot de passe
  bool _obscurePassword = true;

  // Indicateur de chargement
  bool _isLoading = false;

  // ==================================================
  // AUTHENTIFICATION AVEC FASTAPI
  // ==================================================

  Future<void> _handleLogin() async {
    final l10n = AppLocalizations.of(context)!;

    // Empêcher plusieurs connexions simultanées
    if (_isLoading) return;

    // Récupérer les informations saisies
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // Vérifier les champs obligatoires
    if (email.isEmpty || password.isEmpty) {
      _showErrorDialog(l10n.fillAllFields);
      return;
    }

    // Vérifier l'adresse email
    if (!email.contains('@')) {
      _showErrorDialog(l10n.invalidEmail);
      return;
    }

    // Activer le chargement
    setState(() {
      _isLoading = true;
    });

    try {
      // Envoyer les identifiants à FastAPI
      // AuthService récupère et enregistre le JWT
      await AuthService.login(
        email: email,
        password: password,
      );

      // Vérifier que l'écran est toujours actif
      if (!mounted) return;

      // Rediriger vers la liste des contacts
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/contacts',
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      // Traduire le message d'erreur
      _showErrorDialog(_traduireErreur(e));
    } finally {
      // Désactiver le chargement
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ==================================================
  // TRADUCTION DES ERREURS
  // ==================================================

  String _traduireErreur(Object erreur) {
    final l10n = AppLocalizations.of(context)!;

    final message = erreur.toString().toLowerCase();

    if (message.contains('email ou mot de passe incorrect')) {
      return l10n.invalidCredentials;
    }

    if (message.contains('serveur injoignable')) {
      return l10n.serverUnavailable;
    }

    if (message.contains('délai de réponse dépassé')) {
      return l10n.timeout;
    }

    return l10n.serverError;
  }

  // ==================================================
  // AFFICHAGE DES ERREURS
  // ==================================================

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext)!;

        return AlertDialog(
          title: Text(l10n.error),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.ok),
            ),
          ],
        );
      },
    );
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
        backgroundColor: Colors.grey[100],
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: const [
          LanguageButton(color: Colors.blue),
          SizedBox(width: 15),
        ],
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Icône utilisateur
                const Icon(
                  Icons.account_circle,
                  size: 80,
                  color: Colors.blue,
                ),

                const SizedBox(height: 20),

                // Titre de connexion traduit
                Text(
                  l10n.login,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),

                const SizedBox(height: 40),

                // Champ email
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

                const SizedBox(height: 20),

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

                const SizedBox(height: 30),

                // Bouton de connexion
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),

                      // Afficher un chargement pendant la requête
                      child: _isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                              ),
                            )
                          : Text(
                              l10n.loginButton,
                              style: const TextStyle(fontSize: 18),
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Séparateur
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                      ),
                      child: Text(l10n.or),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),

                const SizedBox(height: 20),

                // Bouton de création de compte
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.pushNamed(
                              context,
                              '/signup',
                            );
                          },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                      child: Text(
                        l10n.createAccount,
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Libération des contrôleurs
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}