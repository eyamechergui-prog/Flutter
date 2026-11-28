// Importation des outils de test
import 'package:flutter_test/flutter_test.dart';

// Importation des fonctions de validation
import 'package:flutter_application_2/utils/validators.dart';

void main() {
  // Tests des champs obligatoires
  group('Validation des champs obligatoires', () {
    // Test 1 : champ correctement rempli
    test('Champ valide', () {
      expect(requis('Sami'), isNull);
    });

    // Test 2 : champ vide
    test('Champ vide', () {
      expect(requis(''), isNotNull);
    });

    // Test 3 : valeur nulle
    test('Champ null', () {
      expect(requis(null), isNotNull);
    });

    // Test 4 : champ contenant uniquement des espaces
    test('Champ contenant des espaces', () {
      expect(requis('   '), isNotNull);
    });
  });

  // Tests de validation du téléphone
  group('Validation du numéro de téléphone', () {
    // Test 5 : numéro valide
    test('Numéro valide', () {
      expect(telephone('98123456'), isNull);
    });

    // Test 6 : numéro trop court
    test('Numéro trop court', () {
      expect(telephone('981'), isNotNull);
    });

    // Test 7 : numéro contenant des lettres
    test('Numéro contenant des lettres', () {
      expect(telephone('98a23456'), isNotNull);
    });

    // Test 8 : numéro vide
    test('Numéro vide', () {
      expect(telephone(''), isNotNull);
    });

    // Test 9 : numéro international
    test('Numéro international valide', () {
      expect(telephone('+21698123456'), isNull);
    });

    // Test 10 : numéro contenant des caractères spéciaux
    test('Numéro invalide avec caractères spéciaux', () {
      expect(telephone('98@23456'), isNotNull);
    });
  });
}
