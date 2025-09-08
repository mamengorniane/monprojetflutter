# Relations Client ↔ Système de Gestion (app_ticket)

## Analyse basée sur le Diagramme de Cas d'Utilisation

### 1. Acteurs Identifiés

#### 1.1 Client (Acteur Principal)
- **Rôle** : Utilisateur final qui interagit directement avec le système
- **Position** : À gauche du diagramme, en dehors de la frontière système

#### 1.2 Système_de_gestion (Acteur Secondaire)
- **Rôle** : Système de gestion des files d'attente (app_ticket)
- **Position** : À droite du diagramme, en dehors de la frontière système

### 2. Cas d'Utilisation Identifiés

#### 2.1 Cas d'Utilisation Directs du Client
1. **Demande_tickets** - Demander des tickets
2. **saisier_numeros_ticket** - Saisir les numéros de ticket
3. **consulter_positions** - Consulter les positions dans la file
4. **Annuller_ticket** - Annuler un ticket

#### 2.2 Cas d'Utilisation du Système_de_gestion
1. **generer_tickets** - Générer des tickets
2. **distribier_notification** - Distribuer des notifications

#### 2.3 Cas d'Utilisation Partagés
1. **voir_recevoire_notification** - Voir/recevoir des notifications

### 3. Relations d'Inclusion Identifiées

```
Demande_tickets <<include>> saiser_numeros_ticket
Demande_tickets <<include>> generer_tickets
saisier_numeros_ticket <<include>> consulter_positions
saisier_numeros_ticket <<include>> Annuller_ticket
saisier_numeros_ticket <<include>> voir_recevoire_notification
distribier_notification <<include>> voir_recevoire_notification
```

## Analyse des Besoins (Chapitre 2.1)

### 2.1.1 Besoins des Utilisateurs Finaux (Clients)

#### Besoins Fonctionnels
1. **Génération de tickets**
   - Pouvoir demander un ticket facilement
   - Choisir le type de service (Versement/Retrait)
   - Recevoir un numéro unique

2. **Consultation de l'état**
   - Saisir son numéro de ticket
   - Consulter sa position dans la file
   - Voir le temps d'attente estimé

3. **Gestion des tickets**
   - Annuler un ticket si nécessaire
   - Recevoir des notifications de statut

#### Besoins Non-Fonctionnels
- Interface intuitive et accessible
- Temps de réponse rapide
- Disponibilité 24/7
- Sécurité des données

### 2.1.2 Besoins du Personnel Administratif
- Gestion des tickets en temps réel
- Mise à jour des statuts
- Surveillance de la file d'attente
- Gestion des priorités

### 2.1.3 Besoins Organisationnels
- Optimisation du flux de travail
- Réduction des temps d'attente
- Amélioration de la satisfaction client
- Traçabilité des opérations

## Structure du Diagramme de Séquence

### 3.1 Messages Synchrones (Synchronous)

#### 3.1.1 Demande de Ticket
```
Client → Système_de_gestion : Demande_tickets()
Système_de_gestion → Client : Confirmation + Numéro_ticket
```

#### 3.1.2 Saisie de Numéro
```
Client → Système_de_gestion : saiser_numeros_ticket(numero)
Système_de_gestion → Client : Validation + Données_ticket
```

#### 3.1.3 Consultation de Position
```
Client → Système_de_gestion : consulter_positions(numero)
Système_de_gestion → Client : Position + Temps_estimé
```

#### 3.1.4 Annulation de Ticket
```
Client → Système_de_gestion : Annuller_ticket(numero)
Système_de_gestion → Client : Confirmation_annulation
```

### 3.2 Messages Asynchrones (Asynchronous)

#### 3.2.1 Génération de Ticket
```
Client → Système_de_gestion : Demande_tickets()
Système_de_gestion → Système_de_gestion : generer_tickets()
Système_de_gestion → Client : Notification_génération
```

#### 3.2.2 Distribution de Notifications
```
Système_de_gestion → Client : distribier_notification(message)
Client → Système_de_gestion : Accusé_réception
```

### 3.3 Messages de Retour (Return Messages)

#### 3.3.1 Validation de Données
```
Client → Système_de_gestion : saiser_numeros_ticket(numero)
Système_de_gestion → Système_de_gestion : Validation_interne()
Système_de_gestion → Client : Résultat_validation
```

#### 3.3.2 Calcul de Position
```
Client → Système_de_gestion : consulter_positions(numero)
Système_de_gestion → Système_de_gestion : Calcul_position()
Système_de_gestion → Client : Position_calculée
```

## Types de Messages Détaillés

### 4.1 Messages Synchrones (Synchronous Messages)
- **Caractéristiques** : L'émetteur attend une réponse immédiate
- **Utilisation** : Opérations critiques nécessitant une validation
- **Exemples** :
  - Validation de numéro de ticket
  - Confirmation de création
  - Vérification d'existence

### 4.2 Messages Asynchrones (Asynchronous Messages)
- **Caractéristiques** : L'émetteur ne bloque pas en attendant une réponse
- **Utilisation** : Notifications et opérations en arrière-plan
- **Exemples** :
  - Notifications de changement de statut
  - Génération de tickets
  - Mise à jour de la file d'attente

### 4.3 Messages de Retour (Return Messages)
- **Caractéristiques** : Réponse à un message synchrone
- **Utilisation** : Confirmation et résultats d'opérations
- **Exemples** :
  - Confirmation de succès/échec
  - Données demandées
  - Messages d'erreur

### 4.4 Messages de Création (Create Messages)
- **Caractéristiques** : Création d'objets ou d'instances
- **Utilisation** : Initialisation de nouvelles entités
- **Exemples** :
  - Création d'un nouveau ticket
  - Initialisation d'une session

### 4.5 Messages de Destruction (Destroy Messages)
- **Caractéristiques** : Suppression d'objets ou d'instances
- **Utilisation** : Nettoyage et finalisation
- **Exemples** :
  - Annulation d'un ticket
  - Fermeture de session

## Flux de Communication Détaillé

### 5.1 Flux Principal : Génération de Ticket

```
1. Client → Système_de_gestion : Demande_tickets() [SYNC]
2. Système_de_gestion → Système_de_gestion : generer_tickets() [ASYNC]
3. Système_de_gestion → Système_de_gestion : Calcul_numéro_unique() [SYNC]
4. Système_de_gestion → Système_de_gestion : Créer_ticket() [CREATE]
5. Système_de_gestion → Client : Confirmation_génération() [RETURN]
6. Système_de_gestion → Client : distribier_notification() [ASYNC]
```

### 5.2 Flux Secondaire : Consultation de Position

```
1. Client → Système_de_gestion : saiser_numeros_ticket(numero) [SYNC]
2. Système_de_gestion → Système_de_gestion : Valider_numéro() [SYNC]
3. Système_de_gestion → Système_de_gestion : consulter_positions(numero) [SYNC]
4. Système_de_gestion → Système_de_gestion : Calcul_position() [SYNC]
5. Système_de_gestion → Client : Position_et_temps() [RETURN]
```

### 5.3 Flux Tertiaire : Annulation de Ticket

```
1. Client → Système_de_gestion : Annuller_ticket(numero) [SYNC]
2. Système_de_gestion → Système_de_gestion : Vérifier_existence() [SYNC]
3. Système_de_gestion → Système_de_gestion : Mettre_à_jour_statut() [SYNC]
4. Système_de_gestion → Client : Confirmation_annulation() [RETURN]
5. Système_de_gestion → Client : Notification_annulation() [ASYNC]
```

## Spécifications Fonctionnelles (Chapitre 2.2)

### 6.1 Fonctionnalités Client

#### 6.1.1 Génération de Tickets
- **Entrée** : Type de service (Versement/Retrait)
- **Traitement** : Calcul automatique du numéro
- **Sortie** : Numéro de ticket unique

#### 6.1.2 Consultation de Position
- **Entrée** : Numéro de ticket
- **Traitement** : Calcul de la position dans la file
- **Sortie** : Position et temps d'attente estimé

#### 6.1.3 Annulation de Ticket
- **Entrée** : Numéro de ticket
- **Traitement** : Mise à jour du statut
- **Sortie** : Confirmation d'annulation

### 6.2 Fonctionnalités Système

#### 6.2.1 Gestion des Tickets
- Génération automatique des numéros
- Maintien de l'ordre de la file
- Gestion des statuts

#### 6.2.2 Notifications
- Notifications en temps réel
- Gestion des priorités
- Historique des actions

## Modélisation des Processus (Chapitre 2.3)

### 7.1 Diagrammes de Flux

#### 7.1.1 Flux de Génération
```
Client → Demande → Validation → Génération → Confirmation → Notification
```

#### 7.1.2 Flux de Consultation
```
Client → Saisie → Validation → Calcul → Affichage → Mise à jour
```

#### 7.1.3 Flux d'Annulation
```
Client → Demande → Vérification → Mise à jour → Confirmation → Notification
```

### 7.2 Points de Contrôle

#### 7.2.1 Validation des Entrées
- Format des numéros de ticket
- Existence des tickets
- Permissions d'annulation

#### 7.2.2 Gestion des Erreurs
- Tickets inexistants
- Erreurs de connexion
- Conflits de données

## Conclusion

Les relations entre le Client et le Système_de_gestion sont principalement synchrones pour les opérations critiques (validation, consultation) et asynchrones pour les notifications et mises à jour. Cette architecture garantit une expérience utilisateur fluide tout en maintenant la cohérence des données. 