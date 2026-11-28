// Importation des outils de test Flutter
import 'package:flutter_test/flutter_test.dart';

// Importation de l'application principale
import 'package:flutter_application_2/main.dart';

// Importation de l'écran de connexion
import 'package:flutter_application_2/screens/login_screen.dart';

// Fonction principale des tests
void main() {
  // Vérifier que l'application démarre correctement
  testWidgets('L application affiche la page de connexion', (
    WidgetTester tester,
  ) async {
    // Construire l'application dans l'environnement de test
    await tester.pumpWidget(const MyApp());

    // Attendre la construction de l'interface
    await tester.pumpAndSettle();

    // Vérifier que la page de connexion est affichée
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
