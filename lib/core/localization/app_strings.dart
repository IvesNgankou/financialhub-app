import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/locale_provider.dart';

class AppStrings {
  AppStrings._();

  static const Map<String, Map<String, String>> _dictionary = {
    // ---- Sidebar / navigation ----
    'Tableau de bord': {'fr': 'Tableau de bord', 'en': 'Dashboard'},
    'Dépenses': {'fr': 'Dépenses', 'en': 'Expenses'},
    'Mes dépenses': {'fr': 'Mes dépenses', 'en': 'My expenses'},
    'Nouvelle dépense': {'fr': 'Nouvelle dépense', 'en': 'New expense'},
    'Budgets': {'fr': 'Budgets', 'en': 'Budgets'},
    'Employés': {'fr': 'Employés', 'en': 'Employees'},
    'Entreprises': {'fr': 'Entreprises', 'en': 'Companies'},
    'Notifications': {'fr': 'Notifications', 'en': 'Notifications'},
    'Profil': {'fr': 'Profil', 'en': 'Profile'},
    'Paramètres': {'fr': 'Paramètres', 'en': 'Settings'},
    'Dépenses à valider': {
      'fr': 'Dépenses à valider',
      'en': 'Pending expenses'
    },
    'Réduire': {'fr': 'Réduire', 'en': 'Collapse'},
    'Rechercher partout...': {
      'fr': 'Rechercher partout...',
      'en': 'Search everywhere...'
    },

    // ---- Statuts (ExpenseStatus.label) ----
    'En attente': {'fr': 'En attente', 'en': 'Pending'},
    'Validée': {'fr': 'Validée', 'en': 'Approved'},
    'Rejetée': {'fr': 'Rejetée', 'en': 'Rejected'},

    // ---- Rôles (UserRole.label) ----
    'Super Admin': {'fr': 'Super Admin', 'en': 'Super Admin'},
    'Administrateur': {'fr': 'Administrateur', 'en': 'Admin'},
    'Employé': {'fr': 'Employé', 'en': 'Employee'},

    // ---- Boutons génériques ----
    'Connexion': {'fr': 'Connexion', 'en': 'Log in'},
    'Créer un compte': {'fr': 'Créer un compte', 'en': 'Create account'},
    'Créer mon compte': {'fr': 'Créer mon compte', 'en': 'Create my account'},
    'Suivant': {'fr': 'Suivant', 'en': 'Next'},
    'Retour': {'fr': 'Retour', 'en': 'Back'},
    'Annuler': {'fr': 'Annuler', 'en': 'Cancel'},
    'Confirmer': {'fr': 'Confirmer', 'en': 'Confirm'},
    'Supprimer': {'fr': 'Supprimer', 'en': 'Delete'},
    'Modifier': {'fr': 'Modifier', 'en': 'Edit'},
    'Enregistrer': {'fr': 'Enregistrer', 'en': 'Save'},
    'Enregistrer les modifications': {
      'fr': 'Enregistrer les modifications',
      'en': 'Save changes'
    },
    'Réessayer': {'fr': 'Réessayer', 'en': 'Retry'},
    'Voir tout': {'fr': 'Voir tout', 'en': 'See all'},
    'Voir les demandes': {'fr': 'Voir les demandes', 'en': 'View requests'},
    'Se déconnecter': {'fr': 'Se déconnecter', 'en': 'Log out'},
    'Se connecter': {'fr': 'Se connecter', 'en': 'Log in'},
    'Continuer avec Google': {
      'fr': 'Continuer avec Google',
      'en': 'Continue with Google'
    },
    'Tout marquer comme lu': {
      'fr': 'Tout marquer comme lu',
      'en': 'Mark all as read'
    },
    'Marquer comme lu': {'fr': 'Marquer comme lu', 'en': 'Mark as read'},

    // ---- Actions métier ----
    'Envoyer pour validation': {
      'fr': 'Envoyer pour validation',
      'en': 'Submit for approval'
    },
    'Approuver': {'fr': 'Approuver', 'en': 'Approve'},
    'Rejeter': {'fr': 'Rejeter', 'en': 'Reject'},
    'Créer le budget': {'fr': 'Créer le budget', 'en': 'Create budget'},
    'Nouveau budget': {'fr': 'Nouveau budget', 'en': 'New budget'},
    'Nouvelle entreprise': {'fr': 'Nouvelle entreprise', 'en': 'New company'},
    "Créer l'entreprise": {'fr': "Créer l'entreprise", 'en': 'Create company'},
    "Ajouter un employé": {'fr': "Ajouter un employé", 'en': 'Add employee'},
    "Ajouter l'employé": {'fr': "Ajouter l'employé", 'en': 'Add employee'},
    'Déclarer une nouvelle dépense': {
      'fr': 'Déclarer une nouvelle dépense',
      'en': 'Report a new expense'
    },
    'Supprimer ce budget': {
      'fr': 'Supprimer ce budget',
      'en': 'Delete this budget'
    },
    'Supprimer la dépense': {
      'fr': 'Supprimer la dépense',
      'en': 'Delete expense'
    },
    'Tout supprimer': {'fr': 'Tout supprimer', 'en': 'Delete everything'},

    // ---- Titres d'écrans ----
    'Détail de la dépense': {
      'fr': 'Détail de la dépense',
      'en': 'Expense details'
    },
    'Détail du budget': {'fr': 'Détail du budget', 'en': 'Budget details'},
    "Modifier l'employé": {'fr': "Modifier l'employé", 'en': 'Edit employee'},
    'Nouvel employé': {'fr': 'Nouvel employé', 'en': 'New employee'},
    "Modifier l'entreprise": {
      'fr': "Modifier l'entreprise",
      'en': 'Edit company'
    },

    // ---- États vides (EmptyState) ----
    'Aucune dépense trouvée': {
      'fr': 'Aucune dépense trouvée',
      'en': 'No expenses found'
    },
    'Créez votre première dépense avec le bouton "+".': {
      'fr': 'Créez votre première dépense avec le bouton "+".',
      'en': 'Create your first expense with the "+" button.'
    },
    'Aucune demande en attente': {
      'fr': 'Aucune demande en attente',
      'en': 'No pending requests'
    },
    'Toutes les dépenses ont été traitées.': {
      'fr': 'Toutes les dépenses ont été traitées.',
      'en': 'All expenses have been processed.'
    },
    'Aucun budget créé': {'fr': 'Aucun budget créé', 'en': 'No budget created'},
    'Créez un budget par catégorie pour commencer le suivi.': {
      'fr': 'Créez un budget par catégorie pour commencer le suivi.',
      'en': 'Create a budget per category to start tracking.'
    },
    'Aucun employé pour le moment': {
      'fr': 'Aucun employé pour le moment',
      'en': 'No employees yet'
    },
    'Aucune entreprise enregistrée': {
      'fr': 'Aucune entreprise enregistrée',
      'en': 'No companies registered'
    },
    'Aucune notification': {
      'fr': 'Aucune notification',
      'en': 'No notifications'
    },
    'Vous êtes à jour !': {
      'fr': 'Vous êtes à jour !',
      'en': 'You\'re all caught up!'
    },
    'Aucune notification pour ce filtre': {
      'fr': 'Aucune notification pour ce filtre',
      'en': 'No notifications for this filter'
    },
    'Aucune dépense pour cette catégorie': {
      'fr': 'Aucune dépense pour cette catégorie',
      'en': 'No expenses in this category'
    },
    'Aucune dépense pour le moment': {
      'fr': 'Aucune dépense pour le moment',
      'en': 'No expenses yet'
    },
    'Aucune archive': {'fr': 'Aucune archive', 'en': 'No archives'},

    // ---- Chargement / erreurs ----
    'Chargement en cours...': {
      'fr': 'Chargement en cours...',
      'en': 'Loading...'
    },
    'Un problème est survenu': {
      'fr': 'Un problème est survenu',
      'en': 'Something went wrong'
    },
    'Synchronisation des données...': {
      'fr': 'Synchronisation des données...',
      'en': 'Syncing data...'
    },
    'Synchronisation de vos dépenses...': {
      'fr': 'Synchronisation de vos dépenses...',
      'en': 'Syncing your expenses...'
    },

    // ---- Confirmations ----
    'Cette action est irréversible.': {
      'fr': 'Cette action est irréversible.',
      'en': 'This action cannot be undone.'
    },
    'Supprimer le budget': {'fr': 'Supprimer le budget', 'en': 'Delete budget'},
    'Retirer cet employé': {
      'fr': 'Retirer cet employé',
      'en': 'Remove employee'
    },

    // ---- Champs de formulaire ----
    'Email': {'fr': 'Email', 'en': 'Email'},
    'Adresse email': {'fr': 'Adresse email', 'en': 'Email address'},
    'Mot de passe': {'fr': 'Mot de passe', 'en': 'Password'},
    'Confirmer le mot de passe': {
      'fr': 'Confirmer le mot de passe',
      'en': 'Confirm password'
    },
    'Titre': {'fr': 'Titre', 'en': 'Title'},
    'Description': {'fr': 'Description', 'en': 'Description'},
    'Montant (€)': {'fr': 'Montant (€)', 'en': 'Amount (€)'},
    'Catégorie': {'fr': 'Catégorie', 'en': 'Category'},
    'Date': {'fr': 'Date', 'en': 'Date'},
    'Nom complet': {'fr': 'Nom complet', 'en': 'Full name'},
    "Nom de l'entreprise": {'fr': "Nom de l'entreprise", 'en': 'Company name'},
    'Poste': {'fr': 'Poste', 'en': 'Position'},
    'Montant alloué (€)': {
      'fr': 'Montant alloué (€)',
      'en': 'Allocated amount (€)'
    },

    // ---- Divers ----
    'Bienvenue': {'fr': 'Bienvenue', 'en': 'Welcome'},
    "Connectez-vous à votre espace": {
      'fr': "Connectez-vous à votre espace",
      'en': 'Sign in to your account'
    },
    'ou': {'fr': 'ou', 'en': 'or'},
    'toggle_theme_dark': {
      'fr': 'Passer en mode sombre',
      'en': 'Switch to dark mode'
    },
    'toggle_theme_light': {
      'fr': 'Passer en mode clair',
      'en': 'Switch to light mode'
    },
    'change_language': {'fr': 'Changer de langue', 'en': 'Change language'},
  };

  /// Traduit [text] (le texte français déjà présent dans le code) selon la
  /// locale sélectionnée. Si absent du dictionnaire, retourne [text] tel
  /// quel — jamais d'erreur, jamais de texte vide.
  static String of(WidgetRef ref, String text) {
    final locale = ref.watch(localeProvider).languageCode;
    return _dictionary[text]?[locale] ?? text;
  }
}

/// Raccourci pratique : `tr(ref, 'Texte')` au lieu de `AppStrings.of(ref, 'Texte')`.
String tr(WidgetRef ref, String text) => AppStrings.of(ref, text);
