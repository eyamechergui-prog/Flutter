import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:flutter_application_2/main.dart';
import 'package:flutter_application_2/screens/login_screen.dart';

void main() {
  // Initialiser l'environnement de test Flutter
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // Simuler un stockage sécurisé vide :
    // aucun utilisateur n'est connecté.
    FlutterSecureStorage.setMockInitialValues(
      <String, String>{},
    );
  });

  testWidgets(
    'L application affiche la page de connexion',
    (WidgetTester tester) async {
      // Démarrer l'application
      await tester.pumpWidget(const MyApp());

      // Attendre la vérification de la session
      await tester.pumpAndSettle();

      // Vérifier que la page de connexion est affichée
      expect(
        find.byType(LoginScreen),
        findsOneWidget,
      );
    },
  );
}