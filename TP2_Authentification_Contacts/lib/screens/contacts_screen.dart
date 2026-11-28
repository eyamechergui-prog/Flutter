// Importation des composants Flutter
import 'package:flutter/material.dart';

// Importation du package Provider
import 'package:provider/provider.dart';

// Importation du modèle Contact
import '../models/contact.dart';

// Importation du Provider des contacts
import '../providers/contacts_model.dart';

// Importation du service d'authentification
import '../services/auth_service.dart';

// Importation des traductions FR/AR
import '../l10n/app_localizations.dart';

// Importation des widgets
import '../widgets/contact_card.dart';
import '../widgets/language_button.dart';

// Importation des écrans
import 'add_contact_screen.dart';
import 'contact_detail_screen.dart';

// ==================================================
// ÉCRAN PRINCIPAL DES CONTACTS
// ==================================================

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  // Indicateur de déconnexion en cours
  bool _deconnexionEnCours = false;

  // ==================================================
  // INITIALISATION
  // ==================================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      // Réinitialiser la recherche
      context.read<ContactsModel>().rechercher('');

      // Charger les contacts depuis FastAPI
      _chargerContacts();
    });
  }

  // ==================================================
  // DÉCONNEXION SÉCURISÉE
  // ==================================================

  Future<void> _deconnecter() async {
    // Empêcher plusieurs déconnexions simultanées
    if (!mounted || _deconnexionEnCours) return;

    setState(() {
      _deconnexionEnCours = true;
    });

    // Récupérer le Provider
    final model = context.read<ContactsModel>();

    // Vider les contacts conservés en mémoire
    model.reinitialiser();

    try {
      // Supprimer le JWT du stockage sécurisé
      await AuthService.logout();

      if (!mounted) return;

      // Rediriger vers la connexion
      // Supprimer les anciennes routes de navigation
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } catch (e) {
      if (!mounted) return;

      // Informer l'utilisateur en cas d'erreur
      _afficherMessage(AppLocalizations.of(context)!.serverError);
    } finally {
      if (mounted) {
        setState(() {
          _deconnexionEnCours = false;
        });
      }
    }
  }

  // ==================================================
  // DÉTECTION DES ERREURS D'AUTHENTIFICATION
  // ==================================================

  bool _estErreurAuthentification(String message) {
    final texte = message.toLowerCase();

    return texte.contains('session expirée') ||
        texte.contains('authentification obligatoire') ||
        texte.contains('jeton invalide') ||
        texte.contains('utilisateur non trouvé');
  }

  // ==================================================
  // GESTION DES ERREURS
  // ==================================================

  Future<void> _gererErreur(String message) async {
    if (!mounted || _deconnexionEnCours) return;

    // Si le jeton est absent, invalide ou expiré
    if (_estErreurAuthentification(message)) {
      // Déconnexion automatique
      await _deconnecter();

      return;
    }

    // Sinon afficher une erreur traduite
    _afficherMessage(_traduireErreur(message));
  }

  // ==================================================
  // CHARGEMENT DES CONTACTS
  // ==================================================

  Future<void> _chargerContacts() async {
    if (_deconnexionEnCours) return;

    final model = context.read<ContactsModel>();

    // Charger la liste des contacts
    await model.charger();

    if (!mounted || _deconnexionEnCours) return;

    // Vérifier les erreurs d'authentification
    final erreur = model.error;

    if (erreur != null && _estErreurAuthentification(erreur)) {
      await _deconnecter();
    }
  }

  // ==================================================
  // TRADUCTION DES ERREURS
  // ==================================================

  String _traduireErreur(String message) {
    final l10n = AppLocalizations.of(context)!;

    if (message.contains('Serveur injoignable')) {
      return l10n.serverUnavailable;
    }

    if (message.contains('Délai de réponse dépassé')) {
      return l10n.timeout;
    }

    if (message.contains('Numéro invalide')) {
      return l10n.invalidPhone;
    }

    if (message.contains('Erreur serveur')) {
      return l10n.serverError;
    }

    return message.replaceFirst('Exception: ', '');
  }

  // ==================================================
  // AFFICHAGE DES MESSAGES
  // ==================================================

  void _afficherMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ==================================================
  // AJOUTER UN CONTACT
  // ==================================================

  Future<void> _ajouterContact() async {
    if (_deconnexionEnCours) return;

    // Ouvrir le formulaire d'ajout
    final contact = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(builder: (_) => const AddContactScreen()),
    );

    if (contact == null || !mounted || _deconnexionEnCours) {
      return;
    }

    try {
      final model = context.read<ContactsModel>();

      // Ajouter le contact depuis FastAPI
      await model.ajouter(contact);

      if (!mounted || _deconnexionEnCours) return;

      // Vérifier les erreurs lors de l'actualisation
      if (model.error != null) {
        await _gererErreur(model.error!);
        return;
      }

      // Afficher le message de réussite
      _afficherMessage(AppLocalizations.of(context)!.contactAdded);
    } catch (e) {
      await _gererErreur(e.toString());
    }
  }

  // ==================================================
  // CONSULTER ET MODIFIER UN CONTACT
  // ==================================================

  Future<void> _ouvrirDetail(Contact contact) async {
    if (_deconnexionEnCours) return;

    // Ouvrir la page de détail
    final resultat = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(builder: (_) => ContactDetailScreen(contact: contact)),
    );

    if (resultat == null || !mounted || _deconnexionEnCours) {
      return;
    }

    try {
      final model = context.read<ContactsModel>();

      // Modifier le contact
      await model.modifier(resultat);

      if (!mounted || _deconnexionEnCours) return;

      // Vérifier les erreurs d'actualisation
      if (model.error != null) {
        await _gererErreur(model.error!);
        return;
      }

      // Afficher le message de réussite
      _afficherMessage(AppLocalizations.of(context)!.contactUpdated);
    } catch (e) {
      await _gererErreur(e.toString());
    }
  }

  // ==================================================
  // SUPPRIMER UN CONTACT
  // ==================================================

  Future<bool> _supprimerContact(Contact contact) async {
    if (contact.id == null || _deconnexionEnCours) {
      return false;
    }

    // Demander une confirmation
    final confirmation = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext)!;

        return AlertDialog(
          title: Text(l10n.deleteContact),

          content: Text(l10n.deleteConfirmation(contact.nomComplet)),

          actions: [
            // Annuler la suppression
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(l10n.cancel),
            ),

            // Confirmer la suppression
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(
                l10n.delete,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmation != true || !mounted || _deconnexionEnCours) {
      return false;
    }

    try {
      // Supprimer le contact sur le serveur
      await context.read<ContactsModel>().supprimer(
        contact.id!,
        actualiser: false,
      );

      return mounted && !_deconnexionEnCours;
    } catch (e) {
      await _gererErreur(e.toString());

      return false;
    }
  }

  // ==================================================
  // INTERFACE GRAPHIQUE
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Observer le Provider
    final model = context.watch<ContactsModel>();

    // Récupérer les contacts filtrés
    final contactsVisibles = model.contactsFiltres;

    return Scaffold(
      backgroundColor: Colors.grey[100],

      // ==================================================
      // BARRE SUPÉRIEURE
      // ==================================================
      appBar: AppBar(
        title: Text(l10n.contactsTitle),

        backgroundColor: Colors.blue,

        foregroundColor: Colors.white,

        automaticallyImplyLeading: false,

        actions: [
          // Changement de langue
          const LanguageButton(),

          // Actualisation des contacts
          IconButton(
            icon: const Icon(Icons.refresh),

            tooltip: l10n.refresh,

            onPressed: model.loading || _deconnexionEnCours
                ? null
                : _chargerContacts,
          ),

          // Déconnexion sécurisée
          IconButton(
            icon: const Icon(Icons.logout),

            tooltip: l10n.logout,

            onPressed: _deconnexionEnCours ? null : _deconnecter,
          ),
        ],
      ),

      // ==================================================
      // CONTENU DE LA PAGE
      // ==================================================
      body: SafeArea(
        child: Column(
          children: [
            // Champ de recherche
            Padding(
              padding: const EdgeInsets.all(16),

              child: TextField(
                enabled: !_deconnexionEnCours,

                onChanged: (value) {
                  context.read<ContactsModel>().rechercher(value);
                },

                decoration: InputDecoration(
                  hintText: l10n.searchContact,

                  prefixIcon: const Icon(Icons.search),

                  filled: true,

                  fillColor: Colors.white,

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            // Compteur des contacts
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 16, end: 16),

              child: Row(
                children: [
                  const Icon(Icons.people, color: Colors.blue),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      l10n.contactCount(contactsVisibles.length),

                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ==================================================
            // AFFICHAGE DES CONTACTS
            // ==================================================
            Expanded(
              child: _deconnexionEnCours || model.loading
                  // État de chargement
                  ? const Center(child: CircularProgressIndicator())
                  // État d'erreur
                  : model.error != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 60,
                          ),

                          Padding(
                            padding: const EdgeInsets.all(16),

                            child: Text(
                              _traduireErreur(model.error!),
                              textAlign: TextAlign.center,
                            ),
                          ),

                          // Bouton Réessayer
                          ElevatedButton(
                            onPressed: _chargerContacts,

                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    )
                  // État liste vide
                  : contactsVisibles.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          const Icon(
                            Icons.contacts_outlined,
                            size: 70,
                            color: Colors.grey,
                          ),

                          const SizedBox(height: 16),

                          Text(l10n.noContact),
                        ],
                      ),
                    )
                  // Liste des contacts
                  : ListView.builder(
                      itemCount: contactsVisibles.length,

                      itemBuilder: (context, index) {
                        final contact = contactsVisibles[index];

                        return Dismissible(
                          key: ValueKey(contact.id),

                          // Compatible français et arabe
                          direction: DismissDirection.endToStart,

                          background: Container(
                            color: Colors.red,

                            alignment: AlignmentDirectional.centerEnd,

                            padding: const EdgeInsetsDirectional.only(end: 24),

                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),

                          // Confirmation de suppression
                          confirmDismiss: (_) => _supprimerContact(contact),

                          // Actualiser après la suppression
                          onDismissed: (_) {
                            if (_deconnexionEnCours) return;

                            context.read<ContactsModel>().retirerContact(
                              contact.id!,
                            );

                            _afficherMessage(
                              AppLocalizations.of(this.context)!.contactDeleted,
                            );
                          },

                          // Carte du contact
                          child: ContactCard(
                            contact: contact,

                            onTap: () => _ouvrirDetail(contact),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // ==================================================
      // BOUTON D'AJOUT
      // ==================================================
      floatingActionButton: FloatingActionButton(
        onPressed: model.loading || _deconnexionEnCours
            ? null
            : _ajouterContact,

        backgroundColor: Colors.blue,

        foregroundColor: Colors.white,

        tooltip: l10n.addContact,

        child: const Icon(Icons.add),
      ),
    );
  }
}
