
// Importation des composants graphiques Flutter
import 'package:flutter/material.dart';

// Importation du modèle Contact
import '../models/contact.dart';

// Importation des fonctions de validation
import '../utils/validators.dart';

// Écran permettant d'ajouter ou de modifier un contact
class AddContactScreen extends StatefulWidget {

  // Contact facultatif :
  // null pour un ajout, non null pour une modification
  final Contact? contact;

  const AddContactScreen({
    super.key,
    this.contact,
  });

  @override
  State<AddContactScreen> createState() =>
      _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {

  // Clé permettant de contrôler et de valider le formulaire
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs permettant de récupérer les saisies
  final _nom = TextEditingController();
  final _prenom = TextEditingController();
  final _tel = TextEditingController();

  // Initialisation de l'écran
  @override
  void initState() {
    super.initState();

    // Si un contact existe, préremplir les champs
    if (widget.contact != null) {
      _nom.text = widget.contact!.nom;
      _prenom.text = widget.contact!.prenom;
      _tel.text = widget.contact!.telephone;
    }
  }

  // Fonction appelée lors du clic sur Enregistrer
  void _valider() {

    // Vérifier la validité de tous les champs
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Créer un objet Contact à partir des données saisies
    final contact = Contact(
      id: widget.contact?.id,
      nom: _nom.text.trim(),
      prenom: _prenom.text.trim(),
      telephone: _tel.text.trim(),
    );

    // Fermer l'écran et retourner le contact
    // à l'écran précédent
    Navigator.pop(context, contact);
  }

  // Libération des ressources lorsque l'écran est fermé
  @override
  void dispose() {
    _nom.dispose();
    _prenom.dispose();
    _tel.dispose();

    super.dispose();
  }

  // Construction de l'interface graphique
  @override
  Widget build(BuildContext context) {

    // Déterminer si nous sommes en mode modification
    final estModification = widget.contact != null;

    return Scaffold(

      // Barre supérieure de l'écran
      appBar: AppBar(
        title: Text(
          estModification
              ? 'Modifier un contact'
              : 'Ajouter un contact',
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      // SafeArea protège le contenu de l'écran
      body: SafeArea(

        // Permet de défiler si l'écran est petit
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          // Création du formulaire
          child: Form(
            key: _formKey,

            // Validation automatique après interaction
            autovalidateMode:
                AutovalidateMode.onUserInteraction,

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,

              children: [

                // Icône représentant un contact
                const Icon(
                  Icons.person_add,
                  size: 80,
                  color: Colors.blue,
                ),

                const SizedBox(height: 30),

                // Champ de saisie du prénom
                TextFormField(
                  controller: _prenom,
                  validator: requis,
                  decoration: const InputDecoration(
                    labelText: 'Prénom',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),

                // Champ de saisie du nom
                TextFormField(
                  controller: _nom,
                  validator: requis,
                  decoration: const InputDecoration(
                    labelText: 'Nom',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),

                // Champ de saisie du numéro de téléphone
                TextFormField(
                  controller: _tel,

                  // Afficher un clavier adapté au téléphone
                  keyboardType: TextInputType.phone,

                  // Utiliser le validateur de téléphone
                  validator: telephone,

                  decoration: const InputDecoration(
                    labelText: 'Téléphone',
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 30),

                // Bouton permettant de valider le formulaire
                ElevatedButton.icon(
                  onPressed: _valider,
                  icon: const Icon(Icons.save),
                  label: const Text('Enregistrer'),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Bouton permettant d'annuler la saisie
                OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Annuler'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
