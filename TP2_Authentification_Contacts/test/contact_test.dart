// Importation des outils de test Flutter
import 'package:flutter_test/flutter_test.dart';

// Importation du modèle Contact
import 'package:flutter_application_2/models/contact.dart';

void main() {
  // Regrouper les tests du modèle Contact
  group('Tests du modèle Contact', () {
    // Test 1 : vérifier la création d'un contact
    test('Création d un contact', () {
      final contact = Contact(
        id: 1,
        nom: 'Trabelsi',
        prenom: 'Sami',
        telephone: '98123456',
      );

      expect(contact.id, 1);
      expect(contact.nom, 'Trabelsi');
      expect(contact.prenom, 'Sami');
      expect(contact.telephone, '98123456');
    });

    // Test 2 : vérifier le nom complet
    test('Afficher le nom complet', () {
      final contact = Contact(
        nom: 'Trabelsi',
        prenom: 'Sami',
        telephone: '98123456',
      );

      expect(contact.nomComplet, 'Sami Trabelsi');
    });

    // Test 3 : convertir un contact en JSON
    test('Conversion du contact en JSON', () {
      final contact = Contact(
        id: 1,
        nom: 'Trabelsi',
        prenom: 'Sami',
        telephone: '98123456',
      );

      final json = contact.toJson();

      expect(json['id'], 1);
      expect(json['nom'], 'Trabelsi');
      expect(json['prenom'], 'Sami');
      expect(json['telephone'], '98123456');
    });

    // Test 4 : créer un contact depuis JSON
    test('Création du contact depuis JSON', () {
      final json = {
        'id': 1,
        'nom': 'Trabelsi',
        'prenom': 'Sami',
        'telephone': '98123456',
      };

      final contact = Contact.fromJson(json);

      expect(contact.id, 1);
      expect(contact.nom, 'Trabelsi');
      expect(contact.prenom, 'Sami');
      expect(contact.telephone, '98123456');
    });

    // Test 5 : modifier une copie du contact
    test('Modification avec copyWith', () {
      final contact = Contact(
        id: 1,
        nom: 'Trabelsi',
        prenom: 'Sami',
        telephone: '98123456',
      );

      final contactModifie = contact.copyWith(telephone: '99123456');

      // Vérifier le nouveau numéro
      expect(contactModifie.telephone, '99123456');

      // Vérifier que le contact initial reste inchangé
      expect(contact.telephone, '98123456');

      // Vérifier la conservation des autres données
      expect(contactModifie.id, 1);
      expect(contactModifie.nom, 'Trabelsi');
      expect(contactModifie.prenom, 'Sami');
    });
  });
}
