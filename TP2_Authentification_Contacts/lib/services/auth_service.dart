// Importation pour convertir les données JSON
import 'dart:convert';

// Importation pour gérer les délais d'attente
import 'dart:async';

// Importation pour détecter la plateforme
import 'package:flutter/foundation.dart';

// Importation pour effectuer les requêtes HTTP
import 'package:http/http.dart' as http;

// Importation pour stocker le jeton JWT
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// ==================================================
// SERVICE D'AUTHENTIFICATION
// ==================================================

class AuthService {
  // Instance de stockage sécurisé
  static const _storage = FlutterSecureStorage();

  // Clé utilisée pour enregistrer le JWT
  static const String _tokenKey = 'jwt';

  // Délai maximum d'attente du serveur
  static const _timeout = Duration(seconds: 10);

  // ==================================================
  // ADRESSE DU BACKEND
  // ==================================================

  static String get baseUrl {
    // Adresse utilisée par Flutter Web
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    // Adresse utilisée par l'émulateur Android
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    // Adresse utilisée sur le PC
    return 'http://127.0.0.1:8000';
  }

  // ==================================================
  // EN-TÊTES HTTP
  // ==================================================

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ==================================================
  // GESTION DES ERREURS DU SERVEUR
  // ==================================================

  static String _messageErreur(http.Response response) {
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      // Récupérer le message retourné par FastAPI
      if (data is Map && data['detail'] is String) {
        return data['detail'] as String;
      }

      if (response.statusCode == 422) {
        return 'Données invalides';
      }
    } on FormatException {
      // La réponse du serveur n'est pas au format JSON
    }

    return 'Erreur serveur : ${response.statusCode}';
  }

  // ==================================================
  // INSCRIPTION D'UN UTILISATEUR
  // ==================================================

  static Future<void> register({
    required String nom,
    required String prenom,
    required String email,
    required String password,
  }) async {
    try {
      // Envoyer les informations vers FastAPI
      final response = await http
          .post(
            Uri.parse('$baseUrl/register'),
            headers: _headers,
            body: jsonEncode({
              'nom': nom,
              'prenom': prenom,
              'email': email,
              'password': password,
            }),
          )
          .timeout(_timeout);

      // Vérifier que le compte a bien été créé
      if (response.statusCode != 201) {
        throw Exception(_messageErreur(response));
      }
    } on TimeoutException {
      throw Exception('Délai de réponse dépassé');
    } on http.ClientException {
      throw Exception('Serveur injoignable');
    }
  }

  // ==================================================
  // CONNEXION D'UN UTILISATEUR
  // ==================================================

  static Future<void> login({
    required String email,
    required String password,
  }) async {
    try {
      // Envoyer les identifiants vers FastAPI
      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: _headers,
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(_timeout);

      // Vérifier le résultat de l'authentification
      if (response.statusCode != 200) {
        throw Exception(_messageErreur(response));
      }

      // Décoder la réponse JSON
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      // Récupérer le jeton JWT
      final token = data['access_token'];

      // Vérifier que le jeton est présent
      if (token is! String || token.isEmpty) {
        throw Exception('Jeton JWT manquant');
      }

      // Enregistrer le jeton localement
      await sauvegarderToken(token);
    } on TimeoutException {
      throw Exception('Délai de réponse dépassé');
    } on http.ClientException {
      throw Exception('Serveur injoignable');
    }
  }

  // ==================================================
  // STOCKAGE DU JETON JWT
  // ==================================================

  static Future<void> sauvegarderToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  // ==================================================
  // RÉCUPÉRATION DU JETON JWT
  // ==================================================

  static Future<String?> recupererToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // ==================================================
  // VÉRIFIER LA PRÉSENCE D'UN JETON
  // ==================================================

  // ==================================================
  // VÉRIFICATION DE LA SESSION AUPRÈS DU SERVEUR
  // ==================================================

  static Future<bool> isLoggedIn() async {
    try {
      // Récupérer le jeton enregistré
      final token = await recupererToken();

      // Vérifier sa présence
      if (token == null || token.isEmpty) {
        return false;
      }

      // Vérifier que le serveur accepte toujours le jeton
      final response = await http
          .get(
            Uri.parse('$baseUrl/personnes'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_timeout);

      // Jeton valide
      if (response.statusCode == 200) {
        return true;
      }

      // Jeton invalide ou expiré
      if (response.statusCode == 401) {
        await logout();
      }

      return false;
    } catch (e) {
      // En cas de problème réseau,
      // ne pas autoriser automatiquement l'accès
      return false;
    }
  }

  // ==================================================
  // DÉCONNEXION
  // ==================================================

  static Future<void> logout() async {
    // Supprimer le jeton enregistré
    await _storage.delete(key: _tokenKey);
  }
}
