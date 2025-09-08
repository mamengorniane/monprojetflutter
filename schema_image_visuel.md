# Schéma Visuel en Image - Diagramme de Séquence
## Client ↔ Système_de_gestion (Demande_tickets et generer_tickets)

## 🖼️ IMAGE 1 : Vue d'Ensemble du Flux Principal

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    DIAGRAMME DE SÉQUENCE - VUE D'ENSEMBLE                   │
└─────────────────────────────────────────────────────────────────────────────┘

    👤 CLIENT                    🖥️ SYSTÈME                      🗄️ BASE
                                 DE GESTION                     DE DONNÉES
                                 (app_ticket)                   (Firebase)

    ┌─────────────┐             ┌─────────────────┐            ┌─────────────┐
    │     👤      │             │       🖥️        │            │     🗄️      │
    │   CLIENT    │             │   SYSTÈME DE    │            │    BASE     │
    │             │             │    GESTION      │            │   DE DONNÉES│
    │  (Utilisateur)│             │   (app_ticket)  │            │  (Firebase) │
    └─────────────┘             └─────────────────┘            └─────────────┘
           │                            │                             │
           │                            │                             │
           │ 1. Demande_tickets         │                             │
           │    ("Versement")           │                             │
           │ ──────────────────────────►│                             │
           │                            │                             │
           │                            │ 2. Valider_type_service     │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │                            │ 3. Récupérer_tickets        │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │                            │ 4. Liste_tickets            │
           │                            │ ◄──────────────────────────│
           │                            │                             │
           │                            │ 5. Calculer_numéro          │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │                            │ 6. Déterminer_statut        │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │ 7. Confirmation            │                             │
           │    (numéro_ticket)         │                             │
           │ ◄─────────────────────────│                             │
           │                            │                             │
           │                            │ 8. generer_tickets          │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │                            │ 9. Créer_ticket             │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │                            │ 10. Confirmation_création   │
           │                            │ ◄──────────────────────────│
           │                            │                             │
           │                            │ 11. Mettre_à_jour_file      │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │ 12. Notification           │                             │
           │    ("Ticket généré")       │                             │
           │ ◄─────────────────────────│                             │
           │                            │                             │
           │                            │ 13. Finaliser               │
           │                            │ ──────────────────────────►│
           │                            │                             │
```

## 🖼️ IMAGE 2 : Types de Messages avec Couleurs

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        TYPES DE MESSAGES - LÉGENDE                          │
└─────────────────────────────────────────────────────────────────────────────┘

🔵 MESSAGES SYNCHRONES (SYNC) - Flèche pleine
👤 CLIENT                    🖥️ SYSTÈME
    │                            │
    │ ──────────────────────────►│  Demande_tickets()
    │                            │
    │ ◄───────────────────────── │  Confirmation()

🟢 MESSAGES DE RETOUR (RETURN) - Flèche pointillée
🗄️ BASE                      🖥️ SYSTÈME
    │                            │
    │ ◄───────────────────────── │  Requête()
    │                            │
    │ ──────────────────────────►│  Données()

🟡 MESSAGES DE CRÉATION (CREATE) - Flèche avec stéréotype
🖥️ SYSTÈME                  🗄️ BASE
    │                            │
    │ ──────────────────────────►│  Créer_ticket()
    │                            │
    │ ◄───────────────────────── │  Confirmation()

🔴 MESSAGES ASYNCHRONES (ASYNC) - Flèche ouverte
🖥️ SYSTÈME                  👤 CLIENT
    │                            │
    │ ──────────────────────────►│  Notification()
    │                            │
```

## 🖼️ IMAGE 3 : Phases du Processus

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                            PHASES DU PROCESSUS                              │
└─────────────────────────────────────────────────────────────────────────────┘

🎫 PHASE 1 : DEMANDE DE TICKET (Étapes 1-7)
┌─────────────────────────────────────────────────────────────────────────────┐
│ 👤 CLIENT    🖥️ SYSTÈME    🗄️ BASE                                        │
│     │            │            │                                              │
│     │───1───────►│            │  Demande_tickets("Versement")               │
│     │            │───2───────►│  Valider_type_service()                     │
│     │            │            │                                              │
│     │            │───3───────►│  Récupérer_tickets_existants()              │
│     │            │            │                                              │
│     │            │◄───4───────│  Liste_tickets                              │
│     │            │            │                                              │
│     │            │───5───────►│  Calculer_prochain_numéro()                 │
│     │            │            │                                              │
│     │            │───6───────►│  Déterminer_statut_initial()                │
│     │            │            │                                              │
│     │◄───7───────│            │  Confirmation_demande(numéro)               │
│     │            │            │                                              │
└─────────────────────────────────────────────────────────────────────────────┘

🎫 PHASE 2 : GÉNÉRATION DE TICKET (Étapes 8-13)
┌─────────────────────────────────────────────────────────────────────────────┐
│ 👤 CLIENT    🖥️ SYSTÈME    🗄️ BASE                                        │
│     │            │            │                                              │
│     │            │───8───────►│  generer_tickets()                          │
│     │            │            │                                              │
│     │            │───9───────►│  Créer_ticket()                             │
│     │            │            │                                              │
│     │            │◄───10──────│  Confirmation_création()                    │
│     │            │            │                                              │
│     │            │───11──────►│  Mettre_à_jour_file_attente()               │
│     │            │            │                                              │
│     │◄───12──────│            │  distribier_notification()                  │
│     │            │            │                                              │
│     │            │───13──────►│  Finaliser_génération()                     │
│     │            │            │                                              │
└─────────────────────────────────────────────────────────────────────────────┘
```

## 🖼️ IMAGE 4 : Relations entre Acteurs

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          RELATIONS ENTRE ACTEURS                            │
└─────────────────────────────────────────────────────────────────────────────┘

🔗 RELATION 1 : Client ↔ Système_de_gestion
┌─────────────┐             ┌─────────────────┐
│     👤      │             │       🖥️        │
│   CLIENT    │◄────────────►│   SYSTÈME DE    │
│             │             │    GESTION      │
│ (Utilisateur)│             │   (app_ticket)  │
└─────────────┘             └─────────────────┘
     ▲                              ▲
     │                              │
     │ Demande_tickets()            │ Confirmation_demande()
     │ Notification()               │

🔗 RELATION 2 : Système_de_gestion ↔ Base de données
┌─────────────────┐             ┌─────────────┐
│       🖥️        │             │     🗄️      │
│   SYSTÈME DE    │◄────────────►│    BASE     │
│    GESTION      │             │   DE DONNÉES│
│   (app_ticket)  │             │  (Firebase) │
└─────────────────┘             └─────────────┘
     ▲                              ▲
     │                              │
     │ Récupérer_tickets()          │ Liste_tickets()
     │ Créer_ticket()               │ Confirmation_création()

🔗 RELATION 3 : Système_de_gestion → Client (Notifications)
┌─────────────────┐             ┌─────────────┐
│       🖥️        │             │     👤      │
│   SYSTÈME DE    │─────────────►│   CLIENT    │
│    GESTION      │             │             │
│   (app_ticket)  │             │ (Utilisateur)│
└─────────────────┘             └─────────────┘
     │                              ▲
     │ distribier_notification()    │
     │                              │
```

## 🖼️ IMAGE 5 : Flux Simplifié et Résumé

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        FLUX SIMPLIFIÉ - RÉSUMÉ                              │
└─────────────────────────────────────────────────────────────────────────────┘

👤 CLIENT                    🖥️ SYSTÈME                    🗄️ BASE
                                 DE GESTION                 DE DONNÉES

    ┌─────────────┐             ┌─────────────────┐        ┌─────────────┐
    │     👤      │             │       🖥️        │        │     🗄️      │
    │   CLIENT    │             │   SYSTÈME DE    │        │    BASE     │
    │             │             │    GESTION      │        │   DE DONNÉES│
    │ (Utilisateur)│             │   (app_ticket)  │        │  (Firebase) │
    └─────────────┘             └─────────────────┘        └─────────────┘
           │                            │                         │
           │ 1. Demande                 │                         │
           │ ──────────────────────────►│                         │
           │                            │                         │
           │                            │ 2. Validation           │
           │                            │ ──────────────────────►│
           │                            │                         │
           │                            │ 3. Récupération         │
           │                            │ ──────────────────────►│
           │                            │                         │
           │                            │ 4. Données              │
           │                            │ ◄──────────────────────│
           │                            │                         │
           │ 5. Confirmation            │                         │
           │ ◄─────────────────────────│                         │
           │                            │                         │
           │                            │ 6. Génération           │
           │                            │ ──────────────────────►│
           │                            │                         │
           │                            │ 7. Création             │
           │                            │ ──────────────────────►│
           │                            │                         │
           │                            │ 8. Confirmation         │
           │                            │ ◄──────────────────────│
           │                            │                         │
           │ 9. Notification            │                         │
           │ ◄─────────────────────────│                         │
           │                            │                         │
```

## 🖼️ IMAGE 6 : Légende Complète

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              LÉGENDE COMPLÈTE                               │
└─────────────────────────────────────────────────────────────────────────────┘

🎨 SYMBOLES UTILISÉS :
👤 = Client (utilisateur final)
🖥️ = Système de gestion (application app_ticket)
🗄️ = Base de données (Firebase Firestore)

🔵 TYPES DE FLÈCHES :
──► = Message synchrone (SYNC) - L'émetteur attend une réponse immédiate
◄── = Message de retour (RETURN) - Réponse à un message synchrone
──► = Message de création (CREATE) - Création d'un nouvel objet
──► = Message asynchrone (ASYNC) - L'émetteur ne bloque pas

🎨 COULEURS (version graphique) :
🔵 BLEU = Client (utilisateur final)
🟠 ORANGE = Système de gestion (app_ticket)
🔴 ROUGE = Base de données (Firebase)

📊 ÉTAPES CLÉS :
1.  👤 → 🖥️ : Demande_tickets("Versement")
2.  🖥️ → 🖥️ : Valider_type_service()
3.  🖥️ → 🗄️ : Récupérer_tickets_existants()
4.  🗄️ → 🖥️ : Liste_tickets
5.  🖥️ → 🖥️ : Calculer_prochain_numéro()
6.  🖥️ → 🖥️ : Déterminer_statut_initial()
7.  🖥️ → 👤 : Confirmation_demande(numéro)
8.  🖥️ → 🖥️ : generer_tickets()
9.  🖥️ → 🗄️ : Créer_ticket()
10. 🗄️ → 🖥️ : Confirmation_création
11. 🖥️ → 🖥️ : Mettre_à_jour_file_attente()
12. 🖥️ → 👤 : distribier_notification()
13. 🖥️ → 🖥️ : Finaliser_génération()

🔄 FLUX LOGIQUE :
1. Client initie la demande
2. Système valide et traite
3. Base stocke les données
4. Système confirme au client
5. Système génère le ticket
6. Client reçoit la notification
```

## 🖼️ IMAGE 7 : Schéma Final Intégré

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    SCHÉMA FINAL INTÉGRÉ - VUE COMPLÈTE                     │
└─────────────────────────────────────────────────────────────────────────────┘

    👤 CLIENT                    🖥️ SYSTÈME                      🗄️ BASE
                                 DE GESTION                     DE DONNÉES
                                 (app_ticket)                   (Firebase)

    ┌─────────────┐             ┌─────────────────┐            ┌─────────────┐
    │     👤      │             │       🖥️        │            │     🗄️      │
    │   CLIENT    │             │   SYSTÈME DE    │            │    BASE     │
    │             │             │    GESTION      │            │   DE DONNÉES│
    │ (Utilisateur)│             │   (app_ticket)  │            │  (Firebase) │
    └─────────────┘             └─────────────────┘            └─────────────┘
           │                            │                             │
           │                            │                             │
           │ 1. Demande_tickets         │                             │
           │    ("Versement")           │                             │
           │ ──────────────────────────►│                             │
           │                            │                             │
           │                            │ 2. Valider_type_service     │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │                            │ 3. Récupérer_tickets        │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │                            │ 4. Liste_tickets            │
           │                            │ ◄──────────────────────────│
           │                            │                             │
           │                            │ 5. Calculer_numéro          │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │                            │ 6. Déterminer_statut        │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │ 7. Confirmation            │                             │
           │    (numéro_ticket)         │                             │
           │ ◄─────────────────────────│                             │
           │                            │                             │
           │                            │ 8. generer_tickets          │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │                            │ 9. Créer_ticket             │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │                            │ 10. Confirmation_création   │
           │                            │ ◄──────────────────────────│
           │                            │                             │
           │                            │ 11. Mettre_à_jour_file      │
           │                            │ ──────────────────────────►│
           │                            │                             │
           │ 12. Notification           │                             │
           │    ("Ticket généré")       │                             │
           │ ◄─────────────────────────│                             │
           │                            │                             │
           │                            │ 13. Finaliser               │
           │                            │ ──────────────────────────►│
           │                            │                             │

┌─────────────────────────────────────────────────────────────────────────────┐
│                              RÉSUMÉ DES PHASES                              │
└─────────────────────────────────────────────────────────────────────────────┘

🎫 PHASE 1 : DEMANDE (Étapes 1-7)
   Client → Demande → Validation → Récupération → Calcul → Confirmation

🎫 PHASE 2 : GÉNÉRATION (Étapes 8-13)
   Génération → Création → Confirmation → Mise à jour → Notification → Finalisation

┌─────────────────────────────────────────────────────────────────────────────┐
│                              TYPES DE MESSAGES                              │
└─────────────────────────────────────────────────────────────────────────────┘

🔵 SYNC : Messages synchrones (bloquants)
🟢 RETURN : Messages de retour
🟡 CREATE : Messages de création
🔴 ASYNC : Messages asynchrones (non-bloquants)
```

## 🎯 Points Clés du Schéma Visuel

### ✅ Avantages de cette Représentation
- **Visuel très clair** : Facile à comprendre au premier coup d'œil
- **Structure organisée** : Phases séparées et numérotées
- **Symboles explicites** : Emojis et couleurs pour identifier les acteurs
- **Flux logique** : Ordre des opérations clairement défini
- **Légende complète** : Tous les éléments sont expliqués

### 📊 Caractéristiques du Schéma
- **3 acteurs principaux** : Client, Système_de_gestion, Base de données
- **13 étapes détaillées** : Processus complet de génération de ticket
- **4 types de messages** : SYNC, RETURN, CREATE, ASYNC
- **2 phases distinctes** : Demande et Génération
- **Représentation graphique** : Sous forme d'image/schéma

### 🔄 Flux Logique Simplifié
1. **Client** initie la demande de ticket
2. **Système** valide et traite la demande
3. **Base** fournit les données nécessaires
4. **Système** calcule et génère le ticket
5. **Base** stocke le nouveau ticket
6. **Système** notifie le client
7. **Client** reçoit la confirmation

Ce schéma visuel en image offre une représentation claire, complète et facile à comprendre des interactions entre le Client et le Système_de_gestion pour les cas d'utilisation `Demande_tickets` et `generer_tickets`. 