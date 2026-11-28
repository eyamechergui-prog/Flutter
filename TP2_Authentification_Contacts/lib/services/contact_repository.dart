
// Importation du modèle Contact
import '../models/contact.dart';

// Classe abstraite définissant le contrat de gestion des contacts
abstract class ContactRepository {

  // Récupérer la liste de tous les contacts
  Future<List<Contact>> lister();

  // Ajouter un nouveau contact
  Future<Contact> ajouter(Contact contact);

  // Modifier un contact existant
  Future<Contact> modifier(Contact contact);

  // Supprimer un contact à partir de son identifiant
  Future<void> supprimer(int id);
}
