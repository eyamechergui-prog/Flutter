
// Importation permettant de détecter la plateforme Web
import 'package:flutter/foundation.dart';

// Importation du package SQLite
import 'package:sqflite/sqflite.dart';

// Importation de la version compatible avec le Web
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

// Importation pour construire le chemin de la base
import 'package:path/path.dart';

// Classe responsable de la gestion de la base de données
class DatabaseHelper {

  // Instance unique de DatabaseHelper
  static final DatabaseHelper instance = DatabaseHelper._();

  // Constructeur privé
  DatabaseHelper._();

  // Variable contenant la base de données
  Database? _database;

  // Getter permettant de récupérer la base
  Future<Database> get database async {

    // Retourner la base si elle existe déjà
    if (_database != null) {
      return _database!;
    }

    // Initialiser la base de données
    _database = await _initialiserDatabase();

    return _database!;
  }

  // Fonction permettant de créer ou ouvrir la base
  Future<Database> _initialiserDatabase() async {

    // Utiliser une implémentation compatible avec Chrome
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    }

    // Récupérer le chemin de stockage des bases
    final dossier = await getDatabasesPath();

    // Construire le chemin de la base contacts.db
    final chemin = join(dossier, 'contacts.db');

    // Ouvrir la base ou la créer si elle n'existe pas
    return await openDatabase(
      chemin,
      version: 1,
      onCreate: _creerTable,
    );
  }

  // Fonction exécutée lors de la première création
  Future<void> _creerTable(Database db, int version) async {

    // Création de la table persons
    await db.execute('''
      CREATE TABLE persons (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        telephone TEXT NOT NULL UNIQUE
      )
    ''');
  }
}
