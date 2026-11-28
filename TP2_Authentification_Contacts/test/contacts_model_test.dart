// Importation des outils de test
import 'package:flutter_test/flutter_test.dart';

// Importation du modèle Contact
import 'package:flutter_application_2/models/contact.dart';

// Importation de Provider
import 'package:flutter_application_2/providers/contacts_model.dart';

// Importation du contrat Repository
import 'package:flutter_application_2/services/contact_repository.dart';

// Faux repository utilisé uniquement pour les tests
class FakeRepository implements ContactRepository {
  // Liste de contacts fictifs
  final List<Contact> _contacts = [
    Contact(id: 1, nom: 'Trabelsi', prenom: 'Sami', telephone: '98123456'),
    Contact(id: 2, nom: 'Ben Ali', prenom: 'Amel', telephone: '25123456'),
  ];

  // Simuler une erreur du serveur
  bool erreurServeur = false;

  // Générer les prochains identifiants
  int _nextId = 3;

  // Récupérer les contacts
  @override
  Future<List<Contact>> lister() async {
    if (erreurServeur) {
      throw Exception('Serveur indisponible');
    }

    return List<Contact>.from(_contacts);
  }

  // Ajouter un contact
  @override
  Future<Contact> ajouter(Contact contact) async {
    // Vérifier les doublons
    if (_contacts.any((c) => c.telephone == contact.telephone)) {
      throw Exception('Ce numéro existe déjà');
    }

    final nouveauContact = contact.copyWith(id: _nextId++);

    _contacts.add(nouveauContact);

    return nouveauContact;
  }

  // Modifier un contact
  @override
  Future<Contact> modifier(Contact contact) async {
    final index = _contacts.indexWhere((c) => c.id == contact.id);

    if (index == -1) {
      throw Exception('Contact introuvable');
    }

    _contacts[index] = contact;

    return contact;
  }

  // Supprimer un contact
  @override
  Future<void> supprimer(int id) async {
    _contacts.removeWhere((contact) => contact.id == id);
  }
}

// Fonction principale des tests
void main() {
  late FakeRepository repository;
  late ContactsModel model;

  // Initialiser un nouveau modèle avant chaque test
  setUp(() {
    repository = FakeRepository();
    model = ContactsModel(repository);
  });

  // Libérer les ressources après chaque test
  tearDown(() {
    model.dispose();
  });

  // Test 1 : chargement des contacts
  test('Charger les contacts', () async {
    await model.charger();

    expect(model.items.length, 2);
    expect(model.loading, isFalse);
    expect(model.error, isNull);
  });

  // Test 2 : ajout d'un contact
  test('Ajouter un contact', () async {
    await model.charger();

    await model.ajouter(
      Contact(nom: 'Mansouri', prenom: 'Ahmed', telephone: '55123456'),
    );

    expect(model.items.length, 3);

    expect(model.items.any((c) => c.prenom == 'Ahmed'), isTrue);
  });

  // Test 3 : modification d'un contact
  test('Modifier un contact', () async {
    await model.charger();

    final contact = model.items.first.copyWith(telephone: '99123456');

    await model.modifier(contact);

    expect(model.items.first.telephone, '99123456');
  });

  // Test 4 : suppression d'un contact
  test('Supprimer un contact', () async {
    await model.charger();

    await model.supprimer(1);

    expect(model.items.length, 1);

    expect(model.items.any((c) => c.id == 1), isFalse);
  });

  // Test 5 : rechercher par nom
  test('Rechercher par nom', () async {
    await model.charger();

    model.rechercher('Sami');

    expect(model.contactsFiltres.length, 1);

    expect(model.contactsFiltres.first.prenom, 'Sami');
  });

  // Test 6 : rechercher par téléphone
  test('Rechercher par téléphone', () async {
    await model.charger();

    model.rechercher('25123456');

    expect(model.contactsFiltres.length, 1);

    expect(model.contactsFiltres.first.prenom, 'Amel');
  });

  // Test 7 : recherche sans résultat
  test('Aucun contact trouvé', () async {
    await model.charger();

    model.rechercher('Inexistant');

    expect(model.contactsFiltres, isEmpty);
  });

  // Test 8 : gestion des erreurs serveur
  test('Gérer une erreur serveur', () async {
    repository.erreurServeur = true;

    await model.charger();

    expect(model.error, isNotNull);

    expect(model.error, contains('Serveur indisponible'));

    expect(model.loading, isFalse);
  });

  // Test 9 : refuser un doublon
  test('Refuser un numéro en double', () async {
    await model.charger();

    await expectLater(
      model.ajouter(
        Contact(nom: 'Test', prenom: 'Doublon', telephone: '98123456'),
      ),
      throwsException,
    );

    expect(model.items.length, 2);
  });

  // Test 10 : vérifier les notifications Provider
  test('Notifier les changements', () async {
    int notifications = 0;

    model.addListener(() {
      notifications++;
    });

    await model.charger();

    expect(notifications, greaterThanOrEqualTo(2));
  });
}
