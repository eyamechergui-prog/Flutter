
// Importation du package SQLite
import 'package:sqflite/sqflite.dart';

// Importation du modèle Contact
import '../models/contact.dart';

// Importation du contrat ContactRepository
import 'contact_repository.dart';

// Importation du gestionnaire de la base de données
import 'database_helper.dart';

// Repository permettant de gérer les contacts dans SQLite
class SqliteRepository implements ContactRepository {

  // Instance du gestionnaire de base de données
  final DatabaseHelper _helper = DatabaseHelper.instance;

  // READ : récupérer tous les contacts
  @override
  Future<List<Contact>> lister() async {

    // Récupérer la base de données
    final db = await _helper.database;

    // Lire les contacts triés par nom
    final rows = await db.query(
      'persons',
      orderBy: 'nom ASC',
    );

    // Transformer chaque ligne en objet Contact
    return rows.map(Contact.fromJson).toList();
  }

  // CREATE : ajouter un nouveau contact
  @override
  Future<Contact> ajouter(Contact contact) async {

    final db = await _helper.database;

    try {

      // Convertir le contact en Map
      final data = contact.toJson();

      // Retirer l'identifiant car SQLite le génère
      data.remove('id');

      // Insérer le contact dans la table persons
      final id = await db.insert(
        'persons',
        data,
      );

      // Retourner le contact avec son nouvel identifiant
      return contact.copyWith(id: id);

    } on DatabaseException catch (e) {

      // Vérifier si le numéro existe déjà
      if (e.isUniqueConstraintError()) {
        throw Exception('Ce numéro existe déjà');
      }

      // Transmettre les autres erreurs
      rethrow;
    }
  }

  // UPDATE : modifier un contact existant
  @override
  Future<Contact> modifier(Contact contact) async {

    final db = await _helper.database;

    // Vérifier que le contact possède un identifiant
    if (contact.id == null) {
      throw Exception('Identifiant manquant');
    }

    try {

      // Préparer les données à modifier
      final data = contact.toJson();
      data.remove('id');

      // Modifier le contact correspondant à l'identifiant
      final nombre = await db.update(
        'persons',
        data,
        where: 'id = ?',
        whereArgs: [contact.id],
      );

      // Vérifier que le contact existe
      if (nombre == 0) {
        throw Exception('Contact introuvable');
      }

      return contact;

    } on DatabaseException catch (e) {

      // Gérer les numéros de téléphone en double
      if (e.isUniqueConstraintError()) {
        throw Exception('Ce numéro existe déjà');
      }

      rethrow;
    }
  }

  // DELETE : supprimer un contact
  @override
  Future<void> supprimer(int id) async {

    final db = await _helper.database;

    // Supprimer uniquement le contact correspondant à l'id
    await db.delete(
      'persons',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
