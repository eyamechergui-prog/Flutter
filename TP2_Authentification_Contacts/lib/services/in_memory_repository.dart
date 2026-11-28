
// Importation du modèle Contact
import '../models/contact.dart';

// Importation du contrat ContactRepository
import 'contact_repository.dart';

// Gestion des contacts temporairement en mémoire
class InMemoryRepository implements ContactRepository {

  // Liste privée contenant les contacts de démonstration
  final List<Contact> _contacts = [
    const Contact(
      id: 1,
      nom: 'Trabelsi',
      prenom: 'Sami',
      telephone: '98123456',
    ),
    const Contact(
      id: 2,
      nom: 'Gharbi',
      prenom: 'Leila',
      telephone: '22456789',
    ),
    const Contact(
      id: 3,
      nom: 'Mejri',
      prenom: 'Youssef',
      telephone: '55987654',
    ),
  ];

  // Identifiant du prochain contact
  int _nextId = 4;

  // Récupérer la liste des contacts
  @override
  Future<List<Contact>> lister() async {

    // Retourner une copie de la liste
    return List<Contact>.from(_contacts);
  }

  // Ajouter un contact
  @override
  Future<Contact> ajouter(Contact contact) async {

    // Vérifier si le numéro existe déjà
    final existe = _contacts.any(
      (c) => c.telephone == contact.telephone,
    );

    if (existe) {
      throw Exception('Ce numéro existe déjà');
    }

    // Attribuer un identifiant unique au nouveau contact
    final nouveauContact = contact.copyWith(id: _nextId++);

    // Ajouter le contact dans la liste
    _contacts.add(nouveauContact);

    return nouveauContact;
  }

  // Modifier un contact existant
  @override
  Future<Contact> modifier(Contact contact) async {

    // Rechercher le contact par son identifiant
    final index = _contacts.indexWhere(
      (c) => c.id == contact.id,
    );

    // Vérifier que le contact existe
    if (index == -1) {
      throw Exception('Contact introuvable');
    }

    // Vérifier que le numéro n'appartient pas à un autre contact
    final existe = _contacts.any(
      (c) =>
          c.telephone == contact.telephone &&
          c.id != contact.id,
    );

    if (existe) {
      throw Exception('Ce numéro existe déjà');
    }

    // Remplacer les anciennes informations
    _contacts[index] = contact;

    return contact;
  }

  // Supprimer un contact
  @override
  Future<void> supprimer(int id) async {

    // Supprimer le contact correspondant à l'identifiant
    _contacts.removeWhere((c) => c.id == id);
  }
}
