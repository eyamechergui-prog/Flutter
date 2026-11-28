// Importation des composants graphiques Flutter
import 'package:flutter/material.dart';

// Importation du modèle Contact
import '../models/contact.dart';

// Importation des traductions FR/AR
import '../l10n/app_localizations.dart';

// Importation du bouton de changement de langue
import '../widgets/language_button.dart';

// Importation du formulaire de modification
import 'add_contact_screen.dart';

// Écran permettant de consulter les détails d'un contact
class ContactDetailScreen extends StatelessWidget {
  final Contact contact;

  const ContactDetailScreen({super.key, required this.contact});

  @override
  Widget build(BuildContext context) {
    // Récupérer les traductions actuelles
    final l10n = AppLocalizations.of(context)!;

    // Récupérer l'initiale du prénom
    final initiale = contact.prenom.trim().isNotEmpty
        ? contact.prenom.trim()[0].toUpperCase()
        : '?';

    return Scaffold(
      // Barre supérieure
      appBar: AppBar(
        title: Text(l10n.contactDetails),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: const [LanguageButton()],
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
                child: Text(initiale, style: const TextStyle(fontSize: 45)),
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
                  leading: const Icon(Icons.person, color: Colors.blue),
                  title: Text(l10n.firstName),
                  subtitle: Text(contact.prenom),
                ),
              ),

              // Carte contenant le nom
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person_outline, color: Colors.blue),
                  title: Text(l10n.lastName),
                  subtitle: Text(contact.nom),
                ),
              ),

              // Carte contenant le téléphone
              Card(
                child: ListTile(
                  leading: const Icon(Icons.phone, color: Colors.blue),
                  title: Text(l10n.phone),
                  subtitle: Text(
                    contact.telephone,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.start,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Bouton de modification du contact
              ElevatedButton.icon(
                onPressed: () async {
                  // Ouvrir le formulaire de modification
                  final resultat = await Navigator.push<Contact>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddContactScreen(contact: contact),
                    ),
                  );

                  // Vérifier que l'écran est encore actif
                  if (!context.mounted) return;

                  // Retourner le contact modifié
                  if (resultat != null) {
                    Navigator.pop(context, resultat);
                  }
                },

                icon: const Icon(Icons.edit),

                // Libellé traduit
                label: Text(l10n.editContact),

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),

              const SizedBox(height: 12),

              // Bouton de retour
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(l10n.back),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
