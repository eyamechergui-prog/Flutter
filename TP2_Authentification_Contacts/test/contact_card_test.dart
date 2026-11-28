// Importation des composants Flutter
import 'package:flutter/material.dart';

// Importation des outils de test
import 'package:flutter_test/flutter_test.dart';

// Importation du modèle Contact
import 'package:flutter_application_2/models/contact.dart';

// Importation du widget ContactCard
import 'package:flutter_application_2/widgets/contact_card.dart';

void main() {
  // Contact utilisé dans les différents tests
  final contact = Contact(
    id: 1,
    nom: 'Trabelsi',
    prenom: 'Sami',
    telephone: '98123456',
  );

  // Test 1 : vérifier l'affichage du nom complet
  testWidgets('Afficher le nom complet du contact', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContactCard(contact: contact, onTap: () {}),
        ),
      ),
    );

    expect(find.text('Sami Trabelsi'), findsOneWidget);
  });

  // Test 2 : vérifier l'affichage du téléphone
  testWidgets('Afficher le numéro de téléphone', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContactCard(contact: contact, onTap: () {}),
        ),
      ),
    );

    expect(find.text('98123456'), findsOneWidget);
  });

  // Test 3 : vérifier la présence de l'avatar
  testWidgets('Afficher un avatar', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContactCard(contact: contact, onTap: () {}),
        ),
      ),
    );

    expect(find.byType(CircleAvatar), findsOneWidget);
  });

  // Test 4 : vérifier le clic sur un contact
  testWidgets('Cliquer sur un contact', (WidgetTester tester) async {
    bool clique = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContactCard(
            contact: contact,
            onTap: () {
              clique = true;
            },
          ),
        ),
      ),
    );

    // Simuler un clic
    await tester.tap(find.text('Sami Trabelsi'));

    await tester.pumpAndSettle();

    // Vérifier que le clic a été détecté
    expect(clique, isTrue);
  });
}
