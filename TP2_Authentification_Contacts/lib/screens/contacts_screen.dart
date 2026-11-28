// Importation des composants Flutter
import 'package:flutter/material.dart';

// Importation du package Provider
import 'package:provider/provider.dart';

// Importation du modèle Contact
import '../models/contact.dart';

// Importation du modèle de gestion d'état
import '../providers/contacts_model.dart';

// Importation du widget ContactCard
import '../widgets/contact_card.dart';

// Importation des écrans
import 'add_contact_screen.dart';
import 'contact_detail_screen.dart';

// Écran principal des contacts
class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  // Initialisation de l'écran
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final model = context.read<ContactsModel>();

      // Réinitialiser la recherche
      model.rechercher('');

      // Charger les contacts depuis FastAPI
      model.charger();
    });
  }

  // Actualiser les contacts
  Future<void> _chargerContacts() async {
    await context.read<ContactsModel>().charger();
  }

  // Afficher un message à l'utilisateur
  void _afficherMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Ajouter un contact
  Future<void> _ajouterContact() async {
    // Ouvrir le formulaire d'ajout
    final contact = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(builder: (_) => const AddContactScreen()),
    );

    if (contact == null || !mounted) return;

    try {
      // Ajouter le contact avec Provider
      await context.read<ContactsModel>().ajouter(contact);

      if (!mounted) return;

      _afficherMessage('Contact ajouté avec succès');
    } catch (e) {
      if (!mounted) return;

      _afficherMessage(e.toString());
    }
  }

  // Consulter et modifier un contact
  Future<void> _ouvrirDetail(Contact contact) async {
    final resultat = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(builder: (_) => ContactDetailScreen(contact: contact)),
    );

    if (resultat == null || !mounted) return;

    try {
      // Modifier le contact avec Provider
      await context.read<ContactsModel>().modifier(resultat);

      if (!mounted) return;

      _afficherMessage('Contact modifié avec succès');
    } catch (e) {
      if (!mounted) return;

      _afficherMessage(e.toString());
    }
  }

  // Supprimer un contact
  Future<bool> _supprimerContact(Contact contact) async {
    if (contact.id == null) return false;

    // Demander une confirmation
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Supprimer le contact'),

          content: Text('Voulez-vous supprimer ${contact.nomComplet} ?'),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),

              child: const Text('Annuler'),
            ),

            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),

              child: const Text(
                'Supprimer',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmation != true || !mounted) return false;

    try {
      // Supprimer le contact sur le serveur
      await context.read<ContactsModel>().supprimer(
        contact.id!,
        actualiser: false,
      );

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
    // Observer automatiquement les changements du modèle
    final model = context.watch<ContactsModel>();

    // Récupérer les contacts filtrés
    final contactsVisibles = model.contactsFiltres;

    return Scaffold(
      backgroundColor: Colors.grey[100],

      // Barre supérieure
      appBar: AppBar(
        title: const Text('Répertoire des contacts'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,

        actions: [
          // Actualiser la liste
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
            onPressed: model.loading ? null : _chargerContacts,
          ),

          // Déconnexion
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',

            onPressed: () {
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
                  context.read<ContactsModel>().rechercher(value);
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

            // Compteur des contacts
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),

              child: Row(
                children: [
                  const Icon(Icons.people, color: Colors.blue),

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

            // Zone principale
            Expanded(
              // État de chargement
              child: model.loading
                  ? const Center(child: CircularProgressIndicator())
                  // État d'erreur
                  : model.error != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 60,
                          ),

                          Text(model.error!),

                          ElevatedButton(
                            onPressed: _chargerContacts,
                            child: const Text('Réessayer'),
                          ),
                        ],
                      ),
                    )
                  // Liste vide
                  : contactsVisibles.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,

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
                  // Affichage des contacts
                  : ListView.builder(
                      itemCount: contactsVisibles.length,

                      itemBuilder: (context, index) {
                        final contact = contactsVisibles[index];

                        // Suppression par glissement
                        return Dismissible(
                          key: ValueKey(contact.id),

                          direction: DismissDirection.endToStart,

                          background: Container(
                            color: Colors.red,

                            alignment: AlignmentDirectional.centerEnd,

                            padding: const EdgeInsets.symmetric(horizontal: 24),

                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),

                          // Confirmation de suppression
                          confirmDismiss: (_) => _supprimerContact(contact),

                          // Actualisation après l'animation
                          onDismissed: (_) {
                            context.read<ContactsModel>().retirerContact(
                              contact.id!,
                            );

                            _afficherMessage('Contact supprimé');
                          },

                          // Carte du contact
                          child: ContactCard(
                            contact: contact,

                            onTap: () => _ouvrirDetail(contact),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // Bouton d'ajout
      floatingActionButton: FloatingActionButton(
        onPressed: model.loading ? null : _ajouterContact,

        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        tooltip: 'Ajouter un contact',
        child: const Icon(Icons.add),
      ),
    );
  }
}
