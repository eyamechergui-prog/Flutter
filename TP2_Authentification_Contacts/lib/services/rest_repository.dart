// Importation pour convertir les données JSON
import 'dart:convert';

// Importation pour gérer les délais d'attente
import 'dart:async';

// Importation du package HTTP
import 'package:http/http.dart' as http;

// Importation du modèle Contact
import '../models/contact.dart';

// Importation du contrat ContactRepository
import 'contact_repository.dart';

// Importation du service d'authentification JWT
import 'auth_service.dart';

// ==================================================
// REPOSITORY REST SÉCURISÉ PAR JWT
// ==================================================

class RestRepository implements ContactRepository {
  // Adresse de l'API des contacts
  static String get baseUrl {
    return '${AuthService.baseUrl}/personnes';
  }

  // Délai maximum d'attente
  static const _timeout = Duration(seconds: 10);

  // ==================================================
  // CONSTRUCTION DES EN-TÊTES AVEC JWT
  // ==================================================

  Future<Map<String, String>> _getHeaders() async {
    // Récupérer le jeton depuis le stockage sécurisé
    final token = await AuthService.recupererToken();

    // Vérifier que le jeton existe
    if (token == null || token.isEmpty) {
      throw Exception('Authentification obligatoire');
    }

    // Ajouter le JWT aux en-têtes HTTP
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ==================================================
  // DÉCODAGE JSON
  // ==================================================

  dynamic _decode(http.Response response) {
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  // ==================================================
  // VÉRIFICATION DE LA RÉPONSE HTTP
  // ==================================================

  Future<void> _verifierResponse(http.Response response) async {
    // Les codes 2xx correspondent à un succès
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    // Gérer les jetons invalides ou expirés
    if (response.statusCode == 401) {
      // Supprimer le jeton devenu invalide
      await AuthService.logout();

      throw Exception('Session expirée');
    }

    // Message d'erreur par défaut
    String message = 'Erreur serveur : ${response.statusCode}';

    try {
      final data = _decode(response);

      // Récupérer le message retourné par FastAPI
      if (data is Map && data['detail'] is String) {
        message = data['detail'] as String;
      } else if (response.statusCode == 422) {
        message = 'Données invalides';
      }
    } on FormatException {
      // Conserver le message par défaut
    }

    throw Exception(message);
  }

  // ==================================================
  // GESTION DES REQUÊTES HTTP
  // ==================================================

  Future<http.Response> _executer(Future<http.Response> requete) async {
    try {
      // Attendre la réponse du serveur
      final response = await requete.timeout(_timeout);

      // Vérifier le code HTTP
      await _verifierResponse(response);

      return response;
    } on TimeoutException {
      throw Exception('Délai de réponse dépassé');
    } on http.ClientException {
      throw Exception('Serveur injoignable');
    }
  }

  // ==================================================
  // READ : RÉCUPÉRER TOUS LES CONTACTS
  // ==================================================

  @override
  Future<List<Contact>> lister() async {
    // Récupérer les en-têtes contenant le JWT
    final headers = await _getHeaders();

    // Envoyer une requête GET sécurisée
    final response = await _executer(
      http.get(Uri.parse(baseUrl), headers: headers),
    );

    // Convertir la réponse JSON en liste
    final data = _decode(response) as List;

    // Transformer les données en objets Contact
    return data.map((json) {
      return Contact.fromJson(json as Map<String, dynamic>);
    }).toList();
  }

  // ==================================================
  // CREATE : AJOUTER UN CONTACT
  // ==================================================

  @override
  Future<Contact> ajouter(Contact contact) async {
    // Récupérer les en-têtes sécurisés
    final headers = await _getHeaders();

    // Convertir le contact en JSON
    final data = contact.toJson();

    // L'identifiant sera généré par SQLite
    data.remove('id');

    // Envoyer la requête POST
    final response = await _executer(
      http.post(Uri.parse(baseUrl), headers: headers, body: jsonEncode(data)),
    );

    // Retourner le contact créé
    return Contact.fromJson(_decode(response) as Map<String, dynamic>);
  }

  // ==================================================
  // UPDATE : MODIFIER UN CONTACT
  // ==================================================

  @override
  Future<Contact> modifier(Contact contact) async {
    // Vérifier la présence de l'identifiant
    if (contact.id == null) {
      throw Exception('Identifiant manquant');
    }

    // Récupérer les en-têtes sécurisés
    final headers = await _getHeaders();

    // Préparer les données à modifier
    final data = contact.toJson();
    data.remove('id');

    // Envoyer la requête PUT
    final response = await _executer(
      http.put(
        Uri.parse('$baseUrl/${contact.id}'),
        headers: headers,
        body: jsonEncode(data),
      ),
    );

    // Retourner le contact modifié
    return Contact.fromJson(_decode(response) as Map<String, dynamic>);
  }

  // ==================================================
  // DELETE : SUPPRIMER UN CONTACT
  // ==================================================

  @override
  Future<void> supprimer(int id) async {
    // Récupérer les en-têtes sécurisés
    final headers = await _getHeaders();

    // Envoyer la requête DELETE
    await _executer(http.delete(Uri.parse('$baseUrl/$id'), headers: headers));
  }
}
