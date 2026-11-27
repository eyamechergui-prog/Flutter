
// Importation des composants graphiques de Flutter
import 'package:flutter/material.dart';

// Importation du modèle Contact
import '../models/contact.dart';

// Widget réutilisable permettant d'afficher un contact
class ContactCard extends StatelessWidget {

  // Objet contenant les informations du contact
  final Contact contact;

  // Fonction facultative exécutée lors d'un clic
  final VoidCallback? onTap;

  // Constructeur du widget
  const ContactCard({
    super.key,
    required this.contact,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    // Récupérer la première lettre du prénom en majuscule
    // Vérifier que le prénom n'est pas vide pour éviter une erreur
    final initiale = contact.prenom.trim().isNotEmpty
        ? contact.prenom.trim()[0].toUpperCase()
        : '?';

    // Création de la carte du contact
    return Card(

      // Marges extérieures de la carte
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),

      // ListTile permet d'organiser les éléments sur une ligne
      child: ListTile(

        // Avatar affichant l'initiale du prénom
        leading: CircleAvatar(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          child: Text(initiale),
        ),

        // Affichage du nom complet du contact
        title: Text(
          contact.nomComplet,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        // Affichage du numéro de téléphone
        subtitle: Text(contact.telephone),

        // Icône de téléphone à droite
        trailing: const Icon(
          Icons.call,
          color: Colors.blue,
        ),

        // Action exécutée lors d'un clic sur la carte
        onTap: onTap,
      ),
    );
  }
}
