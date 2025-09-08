# Relations entre Acteurs et Système de Gestion des Files d'Attente

## Résumé des Relations Identifiées

### 1. Acteurs Principaux

#### 1.1 Client (Utilisateur Final)
- **Rôle** : Utilisateur qui génère et consulte ses tickets
- **Interactions principales** :
  - Génération de tickets via l'application client
  - Consultation de l'état de ses demandes
  - Réception de notifications de statut

#### 1.2 Personnel Administratif
- **Rôle** : Gestionnaire de la file d'attente
- **Interactions principales** :
  - Vérification des tickets
  - Mise à jour des statuts
  - Gestion des annulations
  - Surveillance de la file d'attente

#### 1.3 Système de Gestion
- **Rôle** : Infrastructure technique et logique métier
- **Composants** :
  - Base de données Firebase Firestore
  - Services de communication
  - Logique de gestion des états

### 2. Relations Fonctionnelles

#### 2.1 Relation Client ↔ Application Client
```
Client → App Client (app_ticket)
├── Génération de ticket
│   ├── Sélection du type (Versement/Retrait)
│   ├── Calcul automatique du numéro
│   └── Création en base de données
├── Consultation des tickets
│   ├── Liste des tickets générés
│   └── Détails d'un ticket spécifique
└── Interface utilisateur
    ├── Interface intuitive
    └── Feedback visuel
```

#### 2.2 Relation Personnel ↔ Application Administrative
```
Personnel → App Admin (suiviticket)
├── Vérification des tickets
│   ├── Saisie du numéro de ticket
│   ├── Validation de l'existence
│   └── Affichage des informations
├── Gestion des statuts
│   ├── Mise à jour des états
│   ├── Gestion des priorités
│   └── Traitement des exceptions
├── Suivi de la file d'attente
│   ├── Position des tickets
│   ├── Temps d'attente estimé
│   └── Statistiques en temps réel
└── Gestion des annulations
    ├── Annulation de tickets
    └── Justification des annulations
```

#### 2.3 Relation Applications ↔ Base de Données
```
Applications ↔ Firebase Firestore
├── Opérations de lecture
│   ├── Récupération des tickets
│   ├── Recherche par critères
│   └── Écoute en temps réel
├── Opérations d'écriture
│   ├── Création de tickets
│   ├── Mise à jour des statuts
│   └── Suppression d'enregistrements
└── Synchronisation
    ├── Notifications de changements
    ├── Mise à jour automatique
    └── Cohérence des données
```

### 3. Flux de Données Principaux

#### 3.1 Flux de Génération de Ticket
```
1. Client sélectionne le type de service
2. App Client récupère les tickets existants
3. Calcul du prochain numéro disponible
4. Création du ticket en base de données
5. Confirmation au client
6. Notification à l'application administrative
7. Affichage dans l'interface du personnel
```

#### 3.2 Flux de Vérification de Ticket
```
1. Client saisit son numéro de ticket
2. App Admin recherche le ticket en base
3. Validation de l'existence et du statut
4. Calcul de la position dans la file
5. Estimation du temps d'attente
6. Affichage des informations au client
```

#### 3.3 Flux de Gestion Administrative
```
1. Personnel sélectionne un ticket
2. Récupération des détails complets
3. Affichage des informations
4. Mise à jour du statut si nécessaire
5. Confirmation de la mise à jour
6. Notification au client (optionnel)
```

### 4. Points d'Intégration Critiques

#### 4.1 Collection Firestore "tickets"
- **Structure** : Documents avec champs standardisés
- **Filtrage** : Par `appName = 'App_ticket'`
- **Indexation** : Sur `numero`, `status`, `createdAt`
- **Sécurité** : Contrôle d'accès configuré

#### 4.2 Services de Communication
- **FirestoreService** (app_ticket) : Opérations CRUD côté client
- **TicketService** (suiviticket) : Opérations métier côté admin
- **Streams** : Écoute en temps réel des changements

#### 4.3 Validation et Sécurité
- **Validation des entrées** : Format des numéros, statuts autorisés
- **Gestion des erreurs** : Messages explicites, fallbacks
- **Cohérence des données** : Contraintes métier respectées

### 5. Interactions en Temps Réel

#### 5.1 Notifications Automatiques
```
Changement de statut → Notification → Mise à jour interface
├── Ticket créé → App Admin notifiée
├── Statut modifié → Interfaces mises à jour
└── Position changée → Temps estimé recalculé
```

#### 5.2 Synchronisation des Données
```
Base de données ↔ Applications
├── Écoute des changements
├── Mise à jour automatique
├── Cohérence garantie
└── Performance optimisée
```

### 6. Gestion des États

#### 6.1 États des Tickets
- **attente** : Ticket créé, en attente de traitement
- **en_cours** : Ticket en cours de traitement
- **termine** : Ticket traité avec succès
- **annule** : Ticket annulé

#### 6.2 Transitions d'État
```
attente → en_cours → termine
   ↓
annule
```

### 7. Métriques et Suivi

#### 7.1 Indicateurs de Performance
- **Temps de génération** : < 2 secondes
- **Temps de réponse** : < 1 seconde
- **Disponibilité** : 99.9%
- **Cohérence** : 100%

#### 7.2 Métriques Métier
- **Nombre de tickets par jour**
- **Temps d'attente moyen**
- **Taux de satisfaction**
- **Efficacité du traitement**

### 8. Recommandations d'Amélioration

#### 8.1 Fonctionnalités
1. **Authentification** : Système de login sécurisé
2. **Notifications push** : Alertes en temps réel
3. **Historique** : Logs des actions effectuées
4. **Statistiques** : Tableaux de bord analytiques

#### 8.2 Technique
1. **Performance** : Optimisation des requêtes
2. **Sécurité** : Chiffrement des données sensibles
3. **Scalabilité** : Architecture extensible
4. **Monitoring** : Surveillance proactive

### 9. Conclusion

Les relations entre les acteurs et le système sont bien définies avec une séparation claire des responsabilités. L'architecture en deux applications distinctes permet une gestion efficace des rôles et des permissions. L'utilisation de Firebase Firestore assure une synchronisation en temps réel fiable et performante.

Les diagrammes de séquence montrent des flux de données cohérents et une gestion appropriée des états des tickets, garantissant une expérience utilisateur optimale pour tous les acteurs du système. 