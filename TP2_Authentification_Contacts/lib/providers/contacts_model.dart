// Importation de ChangeNotifier
import 'package:flutter/foundation.dart';

// Importation du modèle Contact
import '../models/contact.dart';

// Importation du contrat Repository
import '../services/contact_repository.dart';

// ==================================================
// PROVIDER DE GESTION DES CONTACTS
// ==================================================

class ContactsModel extends ChangeNotifier {
  // Repository utilisé pour accéder aux données
  final ContactRepository repo;

  // Constructeur avec injection du repository
  ContactsModel(this.repo);

  // Liste privée des contacts
  List<Contact> _items = [];

  // Indicateur de chargement
  bool _loading = false;

  // Message d'erreur
  String? _error;

  // Texte de recherche
  String _recherche = '';

  // Identifiant de la session actuelle
  int _sessionVersion = 0;

  // Identifiant du dernier chargement
  int _chargementVersion = 0;

  // ==================================================
  // GETTERS
  // ==================================================

  List<Contact> get items => List.unmodifiable(_items);

  bool get loading => _loading;

  String? get error => _error;

  String get recherche => _recherche;

  int get nombreContacts => _items.length;

  // ==================================================
  // FILTRAGE DES CONTACTS
  // ==================================================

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

  // ==================================================
  // RECHERCHE
  // ==================================================

  void rechercher(String texte) {
    _recherche = texte;

    // Informer l'interface du changement
    notifyListeners();
  }

  // ==================================================
  // CHARGEMENT DES CONTACTS
  // ==================================================

  Future<void> charger() async {
    final session = _sessionVersion;
    final chargement = ++_chargementVersion;

    _loading = true;
    _error = null;

    notifyListeners();

    try {
      // Récupérer les contacts depuis le repository
      final contacts = await repo.lister();

      // Ignorer les réponses d'une ancienne session
      // ou d'un ancien chargement
      if (session != _sessionVersion || chargement != _chargementVersion) {
        return;
      }

      _items = contacts;
    } catch (e) {
      if (session == _sessionVersion && chargement == _chargementVersion) {
        _error = e.toString();
      }
    } finally {
      if (session == _sessionVersion && chargement == _chargementVersion) {
        _loading = false;

        notifyListeners();
      }
    }
  }

  // ==================================================
  // AJOUTER UN CONTACT
  // ==================================================

  Future<void> ajouter(Contact contact) async {
    final session = _sessionVersion;

    await repo.ajouter(contact);

    // Actualiser uniquement la session actuelle
    if (session == _sessionVersion) {
      await charger();
    }
  }

  // ==================================================
  // MODIFIER UN CONTACT
  // ==================================================

  Future<void> modifier(Contact contact) async {
    final session = _sessionVersion;

    await repo.modifier(contact);

    if (session == _sessionVersion) {
      await charger();
    }
  }

  // ==================================================
  // SUPPRIMER UN CONTACT
  // ==================================================

  Future<void> supprimer(int id, {bool actualiser = true}) async {
    final session = _sessionVersion;

    await repo.supprimer(id);

    if (actualiser && session == _sessionVersion) {
      retirerContact(id);
    }
  }

  // ==================================================
  // RETIRER UN CONTACT DE LA LISTE
  // ==================================================

  void retirerContact(int id) {
    _items.removeWhere((contact) => contact.id == id);

    notifyListeners();
  }

  // ==================================================
  // RÉINITIALISER LES DONNÉES APRÈS DÉCONNEXION
  // ==================================================

  void reinitialiser() {
    // Invalider les requêtes de l'ancienne session
    _sessionVersion++;
    _chargementVersion++;

    // Vider la liste des contacts en mémoire
    _items = [];

    // Réinitialiser les états
    _loading = false;
    _error = null;
    _recherche = '';

    // Actualiser l'interface
    notifyListeners();
  }
}
