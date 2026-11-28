// Importation de ChangeNotifier
import 'package:flutter/foundation.dart';

// Importation du modèle Contact
import '../models/contact.dart';

// Importation du contrat Repository
import '../services/contact_repository.dart';

// Classe responsable de la gestion de l'état des contacts
class ContactsModel extends ChangeNotifier {
  // Repository utilisé pour accéder aux données
  final ContactRepository repo;

  // Constructeur avec injection du repository
  ContactsModel(this.repo);

  // Liste privée des contacts
  List<Contact> _items = [];

  // Indicateur de chargement
  bool _loading = false;

  // Message d'erreur éventuel
  String? _error;

  // Texte utilisé pour la recherche
  String _recherche = '';

  // Getters permettant à l'interface de lire l'état
  List<Contact> get items => List.unmodifiable(_items);

  bool get loading => _loading;

  String? get error => _error;

  String get recherche => _recherche;

  int get nombreContacts => _items.length;

  // Retourner les contacts correspondant à la recherche
  List<Contact> get contactsFiltres {
    final texte = _recherche.trim().toLowerCase();

    if (texte.isEmpty) {
      return items;
    }

    return _items.where((contact) {
      return contact.nomComplet.toLowerCase().contains(texte) ||
          contact.telephone.contains(texte);
    }).toList();
  }

  // Modifier le texte de recherche
  void rechercher(String texte) {
    _recherche = texte;

    // Informer les widgets du changement
    notifyListeners();
  }

  // Charger les contacts depuis le repository
  Future<void> charger() async {
    _loading = true;
    _error = null;

    notifyListeners();

    try {
      // Récupérer les contacts depuis FastAPI
      _items = await repo.lister();
    } catch (e) {
      // Enregistrer le message d'erreur
      _error = e.toString();
    } finally {
      // Arrêter le chargement
      _loading = false;

      // Actualiser automatiquement l'interface
      notifyListeners();
    }
  }

  // Ajouter un nouveau contact
  Future<void> ajouter(Contact contact) async {
    await repo.ajouter(contact);

    // Actualiser la liste après l'ajout
    await charger();
  }

  // Modifier un contact existant
  Future<void> modifier(Contact contact) async {
    await repo.modifier(contact);

    // Actualiser la liste après la modification
    await charger();
  }

  // Supprimer un contact sur le serveur
  Future<void> supprimer(int id, {bool actualiser = true}) async {
    await repo.supprimer(id);

    if (actualiser) {
      retirerContact(id);
    }
  }

  // Retirer le contact de la liste affichée
  void retirerContact(int id) {
    _items.removeWhere((contact) => contact.id == id);

    notifyListeners();
  }
}
