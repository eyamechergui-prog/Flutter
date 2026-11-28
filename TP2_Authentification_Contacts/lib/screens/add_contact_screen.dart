// Importation des composants Flutter
import 'package:flutter/material.dart';

// Importation du modèle Contact
import '../models/contact.dart';

// Importation des validateurs
import '../utils/validators.dart';

// Importation des traductions FR/AR
import '../l10n/app_localizations.dart';

// Importation du bouton de langue
import '../widgets/language_button.dart';

// Écran d'ajout et de modification d'un contact
class AddContactScreen extends StatefulWidget {
  // Contact facultatif pour le mode modification
  final Contact? contact;

  const AddContactScreen({super.key, this.contact});

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  // Clé permettant de valider le formulaire
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs des champs
  late final TextEditingController _prenomController;
  late final TextEditingController _nomController;
  late final TextEditingController _telephoneController;

  // Déterminer si le formulaire est en modification
  bool get _estModification => widget.contact != null;

  @override
  void initState() {
    super.initState();

    // Préremplir les champs en mode modification
    _prenomController = TextEditingController(
      text: widget.contact?.prenom ?? '',
    );

    _nomController = TextEditingController(text: widget.contact?.nom ?? '');

    _telephoneController = TextEditingController(
      text: widget.contact?.telephone ?? '',
    );
  }

  // Enregistrer les données du formulaire
  void _enregistrer() {
    // Vérifier la validité des champs
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Construire le contact
    final contact = Contact(
      // Conserver l'identifiant en modification
      id: widget.contact?.id,

      prenom: _prenomController.text.trim(),
      nom: _nomController.text.trim(),
      telephone: _telephoneController.text.trim(),
    );

    // Retourner le contact à l'écran précédent
    Navigator.pop(context, contact);
  }

  @override
  Widget build(BuildContext context) {
    // Récupérer les traductions actuelles
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      // Barre supérieure
      appBar: AppBar(
        title: Text(_estModification ? l10n.editContact : l10n.addContact),

        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,

        actions: const [LanguageButton()],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Form(
            key: _formKey,

            // Actualiser les erreurs pendant la saisie
            autovalidateMode: AutovalidateMode.onUserInteraction,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                const SizedBox(height: 15),

                // Icône selon le mode du formulaire
                Icon(
                  _estModification ? Icons.edit : Icons.person_add,

                  size: 80,
                  color: Colors.blue,
                ),

                const SizedBox(height: 30),

                // Champ prénom
                TextFormField(
                  controller: _prenomController,

                  decoration: InputDecoration(
                    labelText: l10n.firstName,
                    prefixIcon: const Icon(Icons.person),
                    border: const OutlineInputBorder(),
                  ),

                  // Validation bilingue
                  validator: (value) => requis(value, l10n: l10n),
                ),

                const SizedBox(height: 20),

                // Champ nom
                TextFormField(
                  controller: _nomController,

                  decoration: InputDecoration(
                    labelText: l10n.lastName,
                    prefixIcon: const Icon(Icons.person_outline),
                    border: const OutlineInputBorder(),
                  ),

                  validator: (value) => requis(value, l10n: l10n),
                ),

                const SizedBox(height: 20),

                // Champ téléphone
                TextFormField(
                  controller: _telephoneController,

                  keyboardType: TextInputType.phone,

                  // Conserver les numéros en LTR
                  textDirection: TextDirection.ltr,

                  decoration: InputDecoration(
                    labelText: l10n.phone,
                    prefixIcon: const Icon(Icons.phone),
                    border: const OutlineInputBorder(),
                  ),

                  validator: (value) => telephone(value, l10n: l10n),
                ),

                const SizedBox(height: 30),

                // Bouton d'enregistrement
                ElevatedButton.icon(
                  onPressed: _enregistrer,

                  icon: const Icon(Icons.save),

                  label: Text(l10n.save),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,

                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),

                const SizedBox(height: 12),

                // Bouton d'annulation
                OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  child: Text(l10n.cancel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Libérer les ressources
  @override
  void dispose() {
    _prenomController.dispose();
    _nomController.dispose();
    _telephoneController.dispose();

    super.dispose();
  }
}
