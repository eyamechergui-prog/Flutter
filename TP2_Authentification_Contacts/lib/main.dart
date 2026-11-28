// Importation des composants Flutter
import 'package:flutter/material.dart';

// Importation du package Provider
import 'package:provider/provider.dart';

// Importation des écrans
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/contacts_screen.dart';

// Importation des Providers
import 'providers/contacts_model.dart';
import 'providers/locale_provider.dart';

// Importation des services
import 'services/rest_repository.dart';
import 'services/auth_service.dart';

// Importation des traductions FR/AR
import 'l10n/app_localizations.dart';

// ==================================================
// POINT D'ENTRÉE DE L'APPLICATION
// ==================================================

void main() {
  // Initialiser Flutter avant d'utiliser les plugins
  WidgetsFlutterBinding.ensureInitialized();

  // Démarrer l'application avec les Providers
  runApp(
    MultiProvider(
      providers: [
        // Provider responsable des contacts
        ChangeNotifierProvider<ContactsModel>(
          create: (_) => ContactsModel(RestRepository()),
        ),

        // Provider responsable de la langue
        ChangeNotifierProvider<LocaleProvider>(create: (_) => LocaleProvider()),
      ],

      child: const MyApp(),
    ),
  );
}

// ==================================================
// APPLICATION PRINCIPALE
// ==================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Observer la langue sélectionnée
    final localeProvider = context.watch<LocaleProvider?>();

    return MaterialApp(
      // Masquer la bannière Debug
      debugShowCheckedModeBanner: false,

      // Titre traduit automatiquement
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,

      // Langue actuelle
      locale: localeProvider?.locale ?? const Locale('fr'),

      // Configuration des traductions
      localizationsDelegates: AppLocalizations.localizationsDelegates,

      // Langues disponibles
      supportedLocales: AppLocalizations.supportedLocales,

      // Thème de l'application
      theme: ThemeData(primarySwatch: Colors.blue),

      // Route initiale
      initialRoute: '/',

      // Configuration des routes
      routes: {
        // Vérifier la session au démarrage
        '/': (context) => const AuthGuard(),

        // Page de connexion
        '/login': (context) => const LoginScreen(),

        // Page d'inscription
        '/signup': (context) => const SignUpScreen(),

        // Route protégée des contacts
        '/contacts': (context) => const AuthGuard(),
      },
    );
  }
}

// ==================================================
// PROTECTION DES ROUTES : AUTH GUARD
// ==================================================

class AuthGuard extends StatefulWidget {
  const AuthGuard({super.key});

  @override
  State<AuthGuard> createState() => _AuthGuardState();
}

class _AuthGuardState extends State<AuthGuard> {
  // Résultat de la vérification de la session
  late final Future<bool> _sessionFuture;

  @override
  void initState() {
    super.initState();

    // Vérifier la session une seule fois
    // lors de l'ouverture de la route
    _sessionFuture = AuthService.isLoggedIn();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _sessionFuture,

      builder: (context, snapshot) {
        // Attendre la vérification du jeton
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Autoriser l'accès si le jeton est valide
        if (snapshot.data == true) {
          return const ContactsScreen();
        }

        // Sinon afficher la page de connexion
        return const LoginScreen();
      },
    );
  }
}
