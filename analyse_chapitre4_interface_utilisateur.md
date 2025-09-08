# Chapitre 4 : Interface utilisateur et fonctionnalités

## 4.1 Interface utilisateur client (App_ticket)

### 4.1.1 Architecture générale

L'application client `app_ticket` est développée en Flutter avec une architecture modulaire organisée autour de :

- **Pages principales** : `main.dart`, `generate_ticket_page.dart`, `tickets_list_page.dart`, `ticket_detail_page.dart`
- **Services** : `firestore_service.dart`, `notification_service.dart`
- **Modèles** : `ticket.dart`, `user.dart`
- **Widgets** : `ticket_card.dart`

L'interface utilise Material Design 3 avec un thème personnalisé incluant :
- Dégradés de couleurs (bleu à cyan)
- Coins arrondis (borderRadius: 16-28px)
- Élévations et ombres pour la profondeur
- Palette de couleurs cohérente (bleu, orange, vert)

### 4.1.2 Fonctionnalités de génération de tickets

#### Interface de génération (`generate_ticket_page.dart`)

**Design et UX :**
- Fond dégradé jaune (jaune clair à jaune vif) pour créer une ambiance chaleureuse
- Interface centrée avec gestion des états de chargement
- Boutons distinctifs pour "Versement" (vert) et "Retrait" (bleu)
- Gestion d'erreurs avec affichage de messages d'erreur

**Fonctionnalités :**
```dart
// Génération automatique de numéros séquentiels
int numero = numeros.isEmpty ? 1 : (numeros.reduce((a, b) => a > b ? a : b) + 1);

// Attribution intelligente du statut
String status = numero == 1 ? 'en_cours' : 'attente';

// Nettoyage automatique des anciens tickets
await FirestoreService().deleteTicketsOlderThan24h();
```

**Caractéristiques techniques :**
- Numérotation automatique séquentielle
- Attribution intelligente du statut (premier ticket = "en_cours")
- Nettoyage automatique des tickets de plus de 24h
- Intégration Firebase Firestore pour la persistance

### 4.1.3 Affichage des informations en temps réel

#### Liste des tickets (`tickets_list_page.dart`)

**Interface temps réel :**
- Utilisation de `StreamBuilder` pour les mises à jour automatiques
- Tri automatique par numéro de ticket
- Calcul dynamique de la position dans la file

**Logique d'affichage dynamique :**
```dart
// Trouver le premier ticket non terminé
int firstNonTermineIndex = tickets.indexWhere((t) => t.status != 'termine');

// Logique dynamique pour l'affichage du statut
if (ticket.status == 'termine') {
  statutAffiche = 'Terminé';
  badgeColor = Colors.green;
} else if (index == firstNonTermineIndex && firstNonTermineIndex != -1) {
  statutAffiche = 'En cours';
  badgeColor = Colors.orange;
} else {
  statutAffiche = 'En attente';
  badgeColor = Colors.blue;
}
```

#### Détail des tickets (`ticket_detail_page.dart`)

**Informations affichées :**
- Numéro de ticket et application source
- Statut actuel avec code couleur
- Date de création
- Nombre de personnes devant dans la file
- Messages contextuels selon le statut

**Fonctionnalités interactives :**
- Boutons de changement de statut pour l'administration
- Navigation automatique vers le ticket suivant
- Gestion des états de chargement et d'erreur

## 4.2 Interface d'administration (Suiviticket)

### 4.2.1 Architecture générale

L'application d'administration `suiviticket` présente une architecture plus complexe avec :

- **Pages principales** : `HomePage.dart`, `EtatPage.dart`, `NotificationPage.dart`, `AnnulationPage.dart`, `TicketVerificationPage.dart`
- **Services** : `ticket_service.dart`, `notification_service.dart`, `notification_monitor_service.dart`
- **Fonctionnalités avancées** : surveillance automatique, gestion des notifications

### 4.2.2 Fonctionnalités de suivi et contrôle

#### Page d'accueil (`HomePage.dart`)

**Interface principale :**
- Design moderne avec dégradés et transparences
- Affichage du ticket actuel en cours
- Boutons d'action principaux avec badges de notification
- Interface responsive et accessible

**Fonctionnalités de navigation :**
```dart
_buildHomeButton(
  context,
  icon: Icons.access_time,
  label: "Consulter ma position",
  color: Colors.orangeAccent,
  page: EtatPage(ticketData: ticketData),
)
```

#### Suivi de position (`EtatPage.dart`)

**Informations en temps réel :**
- Position actuelle dans la file
- Nombre de personnes devant
- Temps d'attente estimé (5 minutes par personne)
- Total des personnes en attente

**Interface utilisateur :**
- Design avec cartes colorées et icônes
- Affichage hiérarchique des informations
- Gestion des états de chargement et d'erreur
- Messages contextuels selon la position

#### Service de surveillance (`notification_monitor_service.dart`)

**Surveillance automatique :**
```dart
// Surveillance des changements en temps réel
_ticketsSubscription = ticketsCollection
    .where('appName', isEqualTo: 'App_ticket')
    .where('status', whereIn: ['attente', 'en_cours'])
    .snapshots()
    .listen((snapshot) {
  _processTicketsChanges(snapshot);
});

// Vérification périodique (30 secondes)
_monitorTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
  _checkAndSendNotifications();
});
```

**Fonctionnalités avancées :**
- Surveillance continue des changements de statut
- Nettoyage automatique des anciennes données
- Gestion des notifications intelligentes

### 4.2.3 Gestion des priorités et exceptions

#### Vérification des tickets (`TicketVerificationPage.dart`)

**Validation et sécurité :**
- Validation du format des numéros (1-3 chiffres)
- Vérification de l'existence du ticket
- Contrôle des statuts (terminé, annulé, valide)

**Interface de vérification :**
```dart
// Validation du format
if (!RegExp(r'^\d{1,3}$').hasMatch(numeroTicketStr)) {
  setState(() {
    errorMessage = "Le numéro de ticket doit contenir 1 à 3 chiffres.";
  });
  return;
}
```

#### Gestion des annulations (`AnnulationPage.dart`)

**Processus d'annulation :**
- Confirmation obligatoire avant annulation
- Mise à jour du statut vers "annule"
- Redirection automatique vers la page de vérification
- Gestion des erreurs et feedback utilisateur

**Interface de confirmation :**
- Design avec avertissements visuels
- Boutons de confirmation et d'annulation
- Affichage du ticket concerné
- États de chargement pendant le traitement

#### Service de gestion des tickets (`ticket_service.dart`)

**Fonctionnalités de contrôle :**
```dart
// Vérification complète d'un ticket
Future<Map<String, dynamic>> verifierTicket(int numeroTicket) async {
  // Recherche du ticket
  // Vérification du statut
  // Retour des informations de validation
}

// Mise à jour des statuts
Future<bool> mettreAJourStatut(int numeroTicket, String nouveauStatut) async {
  // Mise à jour en base
  // Déclenchement des notifications si nécessaire
}

// Calcul de position dans la file
Future<Map<String, dynamic>> getPositionTicket(int numeroTicket) async {
  // Calcul de la position
  // Estimation du temps d'attente
  // Informations sur la file
}
```

## 4.3 Expérience utilisateur et accessibilité

### 4.3.1 Design et interface utilisateur

#### Cohérence visuelle
- **Palette de couleurs** : Utilisation cohérente de bleus, oranges et verts
- **Typographie** : Hiérarchie claire avec différentes tailles de police
- **Espacement** : Marges et paddings cohérents (16-32px)
- **Formes** : Coins arrondis uniformes (12-28px)

#### Feedback utilisateur
- **États de chargement** : Indicateurs visuels pendant les opérations
- **Messages d'erreur** : Affichage contextuel avec icônes
- **Confirmations** : SnackBars pour les actions réussies
- **Transitions** : Animations fluides entre les pages

### 4.3.2 Accessibilité

#### Navigation
- **Boutons d'action** : Taille suffisante (minimum 44px)
- **Contraste** : Couleurs avec contraste suffisant
- **Icônes** : Utilisation d'icônes Material Design standard
- **Textes alternatifs** : Labels descriptifs pour tous les éléments

#### Responsive Design
- **Adaptation mobile** : Interface optimisée pour les écrans tactiles
- **Flexibilité** : Layouts qui s'adaptent aux différentes tailles d'écran
- **Orientation** : Support des orientations portrait et paysage

### 4.3.3 Fonctionnalités avancées

#### Notifications intelligentes
```dart
// Messages contextuels selon la position
String _generateNotificationMessage(int position, int totalEnAttente) {
  if (position <= 0) {
    return "C'est votre tour ! Veuillez vous présenter au guichet.";
  } else if (position == 1) {
    return "Vous êtes le prochain ! Préparez-vous, votre tour arrive bientôt.";
  } else if (position <= 3) {
    return "Vous êtes en position $position. Plus que quelques minutes d'attente.";
  }
  // ... autres cas
}
```

#### Gestion des états
- **États de chargement** : Indicateurs visuels pendant les requêtes
- **États d'erreur** : Messages d'erreur explicites avec solutions
- **États vides** : Messages informatifs quand aucune donnée n'est disponible
- **États de succès** : Confirmations visuelles des actions réussies

### 4.3.4 Performance et optimisation

#### Optimisations techniques
- **Streams** : Utilisation de StreamBuilder pour les mises à jour en temps réel
- **Nettoyage automatique** : Suppression des anciennes données
- **Gestion mémoire** : Annulation des timers et subscriptions
- **Requêtes optimisées** : Filtrage côté serveur pour réduire le trafic

#### Expérience utilisateur
- **Temps de réponse** : Interface réactive avec feedback immédiat
- **Persistance** : Sauvegarde automatique des données
- **Synchronisation** : Mises à jour en temps réel entre les applications
- **Robustesse** : Gestion des erreurs de réseau et de connexion

## Conclusion

Les deux applications offrent une expérience utilisateur complète et moderne :

**App_ticket (Client)** : Interface simple et intuitive pour la génération et le suivi des tickets, avec des fonctionnalités de base bien pensées.

**Suiviticket (Administration)** : Interface avancée avec surveillance automatique, notifications intelligentes et gestion complète des priorités et exceptions.

L'ensemble forme un système cohérent avec une excellente expérience utilisateur, une accessibilité respectée et des fonctionnalités robustes pour la gestion des files d'attente.

