
// Importation des composants graphiques Flutter
import 'package:flutter/material.dart';

// Importation du modèle Contact
import '../models/contact.dart';

// Importation de la couche de gestion des données
import '../services/contact_repository.dart';
import '../services/sqlite_repository.dart';

// Importation du widget d'affichage d'un contact
import '../widgets/contact_card.dart';

// Importation des écrans d'ajout et de détail
import 'add_contact_screen.dart';
import 'contact_detail_screen.dart';

// Écran principal de gestion des contacts
class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() =>
      _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {

  // Repository utilisé pour gérer les contacts en mémoire
  // Repository permettant de stocker les contacts dans SQLite
  final ContactRepository _repository = SqliteRepository();

  // Liste contenant les contacts
  List<Contact> _contacts = [];

  // Variable contenant le texte recherché
  String _recherche = '';

  // Indicateur de chargement
  bool _isLoading = true;

  // Message d'erreur éventuel
  String? _erreur;

  // Initialisation de l'écran
  @override
  void initState() {
    super.initState();

    // Charger les contacts au démarrage
    _chargerContacts();
  }

  // Fonction permettant de charger les contacts
  Future<void> _chargerContacts() async {

    setState(() {
      _isLoading = true;
      _erreur = null;
    });

    try {

      // Récupérer les contacts depuis le repository
      final contacts = await _repository.lister();

      // Vérifier que l'écran est toujours actif
      if (!mounted) return;

      setState(() {
        _contacts = contacts;
      });

    } catch (e) {

      if (!mounted) return;

      setState(() {
        _erreur = e.toString();
      });

    } finally {

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Fonction permettant d'afficher un message
  void _afficherMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // Fonction permettant d'ajouter un contact
  Future<void> _ajouterContact() async {

    // Ouvrir le formulaire d'ajout
    final contact = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddContactScreen(),
      ),
    );

    // Vérifier que l'utilisateur n'a pas annulé
    if (contact == null || !mounted) return;

    try {

      // Ajouter le contact dans le repository
      await _repository.ajouter(contact);

      if (!mounted) return;

      // Actualiser la liste
      await _chargerContacts();

      if (!mounted) return;

      _afficherMessage('Contact ajouté avec succès');

    } catch (e) {

      if (!mounted) return;

      _afficherMessage(e.toString());
    }
  }

  // Fonction permettant de consulter et modifier un contact
  Future<void> _ouvrirDetail(Contact contact) async {

    // Ouvrir l'écran de détail
    final resultat = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(
        builder: (context) => ContactDetailScreen(
          contact: contact,
        ),
      ),
    );

    // Vérifier si un contact modifié a été retourné
    if (resultat == null || !mounted) return;

    try {

      // Modifier le contact dans le repository
      await _repository.modifier(resultat);

      if (!mounted) return;

      // Actualiser la liste
      await _chargerContacts();

      if (!mounted) return;

      _afficherMessage('Contact modifié avec succès');

    } catch (e) {

      if (!mounted) return;

      _afficherMessage(e.toString());
    }
  }

  // Fonction permettant de supprimer un contact
  Future<bool> _supprimerContact(Contact contact) async {

    // Vérifier que le contact possède un identifiant
    if (contact.id == null) return false;

    // Afficher une boîte de dialogue de confirmation
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Supprimer le contact'),

          content: Text(
            'Voulez-vous supprimer ${contact.nomComplet} ?',
          ),

          actions: [

            // Annuler la suppression
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Annuler'),
            ),

            // Confirmer la suppression
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Supprimer',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    // Arrêter si l'utilisateur refuse la suppression
    if (confirmation != true || !mounted) return false;

    try {

      // Supprimer le contact depuis le repository
      await _repository.supprimer(contact.id!);

      return mounted;

    } catch (e) {

      if (mounted) {
        _afficherMessage(e.toString());
      }

      return false;
    }
  }

  // Construction de l'interface graphique
  @override
  Widget build(BuildContext context) {

    // Transformer la recherche en minuscules
    final recherche = _recherche.trim().toLowerCase();

    // Filtrer les contacts par nom complet ou téléphone
    final contactsVisibles = _contacts.where((contact) {

      return contact.nomComplet
              .toLowerCase()
              .contains(recherche) ||
          contact.telephone.contains(recherche);

    }).toList();

    return Scaffold(

      backgroundColor: Colors.grey[100],

      // Barre supérieure
      appBar: AppBar(
        title: const Text('Répertoire des contacts'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,

        actions: [

          // Bouton permettant d'actualiser la liste
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
            onPressed: _isLoading ? null : _chargerContacts,
          ),

          // Bouton de déconnexion
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',

            onPressed: () {

              // Retourner à l'écran de connexion
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [

            // Champ de recherche
            Padding(
              padding: const EdgeInsets.all(16),

              child: TextField(
                onChanged: (value) {

                  // Actualiser l'affichage à chaque saisie
                  setState(() {
                    _recherche = value;
                  });
                },

                decoration: InputDecoration(
                  hintText: 'Rechercher un contact...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            // Affichage du nombre de contacts visibles
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
              ),

              child: Row(
                children: [

                  const Icon(
                    Icons.people,
                    color: Colors.blue,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    'Nombre de contacts : ${contactsVisibles.length}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Zone principale d'affichage
            Expanded(

              // État 1 : chargement
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )

                  // État 2 : erreur
                  : _erreur != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,

                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 60,
                              ),

                              Text(_erreur!),

                              ElevatedButton(
                                onPressed: _chargerContacts,
                                child: const Text('Réessayer'),
                              ),
                            ],
                          ),
                        )

                      // État 3 : liste vide
                      : contactsVisibles.isEmpty
                          ? const Center(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,

                                children: [
                                  Icon(
                                    Icons.contacts_outlined,
                                    size: 70,
                                    color: Colors.grey,
                                  ),

                                  SizedBox(height: 16),

                                  Text('Aucun contact trouvé'),
                                ],
                              ),
                            )

                          // État 4 : affichage des contacts
                          : ListView.builder(

                              itemCount: contactsVisibles.length,

                              itemBuilder: (context, index) {

                                final contact =
                                    contactsVisibles[index];

                                // Dismissible permet de supprimer
                                // un contact par glissement
                                return Dismissible(

                                  // Clé unique du contact
                                  key: ValueKey(contact.id),

                                  // Autoriser le glissement vers la fin inverse
                                  direction:
                                      DismissDirection.endToStart,

                                  // Arrière-plan rouge
                                  background: Container(
                                    color: Colors.red,

                                    alignment:
                                        AlignmentDirectional.centerEnd,

                                    padding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),

                                    child: const Icon(
                                      Icons.delete,
                                      color: Colors.white,
                                    ),
                                  ),

                                  // Demander une confirmation
                                  confirmDismiss: (_) =>
                                      _supprimerContact(contact),

                                  // Retirer le contact de la liste
                                  onDismissed: (_) {

                                    setState(() {
                                      _contacts.removeWhere(
                                        (c) => c.id == contact.id,
                                      );
                                    });

                                    _afficherMessage(
                                      'Contact supprimé',
                                    );
                                  },

                                  // Afficher le widget ContactCard
                                  child: ContactCard(
                                    contact: contact,

                                    // Ouvrir l'écran de détail
                                    onTap: () =>
                                        _ouvrirDetail(contact),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),

      // Bouton flottant pour ajouter un contact
      floatingActionButton: FloatingActionButton(
        onPressed: _isLoading ? null : _ajouterContact,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        tooltip: 'Ajouter un contact',
        child: const Icon(Icons.add),
      ),
    );
  }
}
