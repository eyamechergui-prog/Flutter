// Importation des composants Flutter
import 'package:flutter/material.dart';

// Importation du package Provider
import 'package:provider/provider.dart';

// Importation des écrans
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/contacts_screen.dart';

// Importation du modèle de gestion des contacts
import 'providers/contacts_model.dart';

// Importation du repository REST
import 'services/rest_repository.dart';

// Point d'entrée de l'application
void main() {
  // Initialisation de l'environnement Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // Démarrage de l'application avec Provider
  runApp(
    ChangeNotifierProvider<ContactsModel>(
      // Injection du repository REST dans ContactsModel
      create: (_) => ContactsModel(RestRepository()),

      // Application principale
      child: const MyApp(),
    ),
  );
}

// Application principale
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Masquer la bannière Debug
      debugShowCheckedModeBanner: false,

      // Titre de l'application
      title: "Mon App d'Authentification",

      // Configuration du thème
      theme: ThemeData(primarySwatch: Colors.blue),

      // Route initiale
      initialRoute: '/',

      // Configuration des routes de navigation
      routes: {
        // Page d'accueil
        '/': (context) => const LoginScreen(),

        // Page de connexion
        '/login': (context) => const LoginScreen(),

        // Page d'inscription
        '/signup': (context) => const SignUpScreen(),

        // Page de gestion des contacts
        '/contacts': (context) => const ContactsScreen(),
      },
    );
  }
}
