
// Importation pour convertir les données JSON
import 'dart:convert';

// Importation pour gérer les délais d'attente
import 'dart:async';

// Importation permettant de détecter la plateforme
import 'package:flutter/foundation.dart';

// Importation du package HTTP
import 'package:http/http.dart' as http;

// Importation du modèle Contact
import '../models/contact.dart';

// Importation du contrat ContactRepository
import 'contact_repository.dart';

// Repository permettant de communiquer avec FastAPI
class RestRepository implements ContactRepository {

  // Adresse de l'API selon la plateforme utilisée
  static String get baseUrl {

    // Adresse utilisée depuis Chrome
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/personnes';
    }

    // Adresse utilisée depuis l'émulateur Android
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/personnes';
    }

    // Adresse utilisée depuis le PC
    return 'http://127.0.0.1:8000/personnes';
  }

  // En-têtes des requêtes HTTP
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Délai maximum d'attente d'une réponse
  static const _timeout = Duration(seconds: 10);

  // Fonction permettant de décoder une réponse JSON
  dynamic _decode(http.Response response) {
    return jsonDecode(
      utf8.decode(response.bodyBytes),
    );
  }

  // Fonction permettant de vérifier la réponse du serveur
  void _verifierResponse(http.Response response) {

    // Les codes HTTP 2xx correspondent à un succès
    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return;
    }

    // Gérer les messages d'erreur retournés par FastAPI
    String message = 'Erreur serveur : ${response.statusCode}';

    try {
      final data = _decode(response);

      if (data is Map && data['detail'] is String) {
        message = data['detail'] as String;
      } else if (response.statusCode == 422) {
        message = 'Données invalides';
      }

    } on FormatException {
      // Conserver le message par défaut si la réponse
      // n'est pas au format JSON
    }

    throw Exception(message);
  }

  // Fonction commune pour gérer les erreurs réseau
  Future<http.Response> _executer(
    Future<http.Response> requete,
  ) async {

    try {

      // Attendre la réponse du serveur
      final response = await requete.timeout(_timeout);

      // Vérifier le code HTTP
      _verifierResponse(response);

      return response;

    } on TimeoutException {

      throw Exception('Délai de réponse dépassé');

    } on http.ClientException {

      throw Exception('Serveur injoignable');
    }
  }

  // READ : récupérer tous les contacts
  @override
  Future<List<Contact>> lister() async {

    // Envoyer une requête GET
    final response = await _executer(
      http.get(
        Uri.parse(baseUrl),
        headers: _headers,
      ),
    );

    // Convertir la réponse JSON en liste
    final data = _decode(response) as List;

    // Transformer chaque élément en objet Contact
    return data.map((json) {
      return Contact.fromJson(
        json as Map<String, dynamic>,
      );
    }).toList();
  }

  // CREATE : ajouter un nouveau contact
  @override
  Future<Contact> ajouter(Contact contact) async {

    // Convertir le contact en Map
    final data = contact.toJson();

    // Le serveur génère automatiquement l'identifiant
    data.remove('id');

    // Envoyer une requête POST
    final response = await _executer(
      http.post(
        Uri.parse(baseUrl),
        headers: _headers,
        body: jsonEncode(data),
      ),
    );

    // Retourner le contact créé par le serveur
    return Contact.fromJson(
      _decode(response) as Map<String, dynamic>,
    );
  }

  // UPDATE : modifier un contact
  @override
  Future<Contact> modifier(Contact contact) async {

    // Vérifier que le contact possède un identifiant
    if (contact.id == null) {
      throw Exception('Identifiant manquant');
    }

    final data = contact.toJson();
    data.remove('id');

    // Envoyer une requête PUT avec l'identifiant
    final response = await _executer(
      http.put(
        Uri.parse('$baseUrl/${contact.id}'),
        headers: _headers,
        body: jsonEncode(data),
      ),
    );

    // Retourner le contact modifié
    return Contact.fromJson(
      _decode(response) as Map<String, dynamic>,
    );
  }

  // DELETE : supprimer un contact
  @override
  Future<void> supprimer(int id) async {

    // Envoyer une requête DELETE au serveur
    await _executer(
      http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: _headers,
      ),
    );
  }
}
