
// Classe représentant un contact dans l'application
class Contact {

  // Identifiant unique du contact (peut être null avant l'enregistrement)
  final int? id;

  // Informations personnelles du contact
  final String nom;
  final String prenom;
  final String telephone;

  // Constructeur de la classe Contact
  // required : indique que le paramètre est obligatoire
  const Contact({
    this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
  });

  // Getter permettant de récupérer le nom complet du contact
  String get nomComplet => '$prenom $nom';

  // Constructeur factory permettant de convertir
  // des données JSON en un objet Contact
  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'] as int?,
      nom: json['nom'] as String,
      prenom: json['prenom'] as String,
      telephone: json['telephone'] as String,
    );
  }

  // Méthode permettant de convertir un objet Contact
  // en Map pour l'enregistrer dans SQLite
  // ou l'envoyer à l'API REST sous forme JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'telephone': telephone,
    };
  }

  // Méthode permettant de créer une copie du contact
  // en modifiant uniquement les propriétés souhaitées
  Contact copyWith({
    int? id,
    String? nom,
    String? prenom,
    String? telephone,
  }) {
    return Contact(
      // L'opérateur ?? conserve l'ancienne valeur
      // si aucune nouvelle valeur n'est fournie
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      telephone: telephone ?? this.telephone,
    );
  }
}
