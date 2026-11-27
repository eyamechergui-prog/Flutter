
// Importation des composants graphiques Flutter
import 'package:flutter/material.dart';

// Importation du modèle Contact
import '../models/contact.dart';

// Importation du formulaire de modification
import 'add_contact_screen.dart';

// Écran permettant de consulter les détails d'un contact
class ContactDetailScreen extends StatelessWidget {

  // Contact dont on souhaite afficher les informations
  final Contact contact;

  // Constructeur de l'écran
  const ContactDetailScreen({
    super.key,
    required this.contact,
  });

  @override
  Widget build(BuildContext context) {

    // Récupérer l'initiale du prénom
    final initiale = contact.prenom.trim().isNotEmpty
        ? contact.prenom.trim()[0].toUpperCase()
        : '?';

    return Scaffold(

      // Barre supérieure de l'écran
      appBar: AppBar(
        title: const Text('Détail du contact'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [

              const SizedBox(height: 30),

              // Avatar du contact
              CircleAvatar(
                radius: 55,
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                child: Text(
                  initiale,
                  style: const TextStyle(fontSize: 45),
                ),
              ),

              const SizedBox(height: 20),

              // Affichage du nom complet
              Text(
                contact.nomComplet,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              // Carte contenant le prénom
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.person,
                    color: Colors.blue,
                  ),
                  title: const Text('Prénom'),
                  subtitle: Text(contact.prenom),
                ),
              ),

              // Carte contenant le nom
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.person_outline,
                    color: Colors.blue,
                  ),
                  title: const Text('Nom'),
                  subtitle: Text(contact.nom),
                ),
              ),

              // Carte contenant le téléphone
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.phone,
                    color: Colors.blue,
                  ),
                  title: const Text('Téléphone'),
                  subtitle: Text(contact.telephone),
                ),
              ),

              const SizedBox(height: 30),

              // Bouton de modification du contact
              ElevatedButton.icon(
                onPressed: () async {

                  // Ouvrir le formulaire avec le contact existant
                  final resultat =
                      await Navigator.push<Contact>(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddContactScreen(
                        contact: contact,
                      ),
                    ),
                  );

                  // Vérifier que l'écran est toujours actif
                  if (!context.mounted) return;

                  // Retourner le contact modifié
                  // à l'écran principal
                  if (resultat != null) {
                    Navigator.pop(context, resultat);
                  }
                },

                icon: const Icon(Icons.edit),
                label: const Text('Modifier le contact'),

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Bouton de retour à la liste
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Retour'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
