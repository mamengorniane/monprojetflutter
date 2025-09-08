# Schéma Simple et Visuel du Diagramme de Séquence

## 🎯 Figure 1 : Vue d'Ensemble du Flux

```
    👤 CLIENT                    🖥️ SYSTÈME                      🗄️ BASE
                                 DE GESTION                     DE DONNÉES
                                 (app_ticket)                   (Firebase)

    ┌─────────┐                 ┌─────────────┐                ┌─────────┐
    │   👤    │                 │     🖥️      │                │   🗄️    │
    │ Client  │                 │  Système    │                │  Base   │
    │         │                 │  de gestion │                │  de     │
    └─────────┘                 └─────────────┘                │ données │
         │                            │                        └─────────┘
         │                            │                             │
         │ 1. Demande ticket          │                             │
         │ ──────────────────────────►│                             │
         │                            │                             │
         │                            │ 2. Validation interne       │
         │                            │ ──────────────────────────►│
         │                            │                             │
         │                            │ 3. Récupérer tickets        │
         │                            │ ──────────────────────────►│
         │                            │                             │
         │                            │ 4. Liste tickets            │
         │                            │ ◄──────────────────────────│
         │                            │                             │
         │                            │ 5. Calcul numéro            │
         │                            │ ──────────────────────────►│
         │                            │                             │
         │                            │ 6. Définir statut           │
         │                            │ ──────────────────────────►│
         │                            │                             │
         │ 7. Confirmation            │                             │
         │ ◄─────────────────────────│                             │
         │                            │                             │
         │                            │ 8. Générer ticket           │
         │                            │ ──────────────────────────►│
         │                            │                             │
         │                            │ 9. Créer en base            │
         │                            │ ──────────────────────────►│
         │                            │                             │
         │                            │ 10. Confirmation création   │
         │                            │ ◄──────────────────────────│
         │                            │                             │
         │                            │ 11. Mettre à jour file      │
         │                            │ ──────────────────────────►│
         │                            │                             │
         │ 12. Notification           │                             │
         │ ◄─────────────────────────│                             │
         │                            │                             │
         │                            │ 13. Finaliser               │
         │                            │ ──────────────────────────►│
         │                            │                             │
```

## 🔵 Figure 2 : Types de Messages

### Messages Synchrones (SYNC)
```
👤 CLIENT                    🖥️ SYSTÈME
    │                            │
    │ ──────────────────────────►│  Demande_tickets()
    │                            │
    │ ◄───────────────────────── │  Confirmation()
    │                            │
```

### Messages de Retour (RETURN)
```
🗄️ BASE                      🖥️ SYSTÈME
    │                            │
    │ ◄───────────────────────── │  Requête()
    │                            │
    │ ──────────────────────────►│  Données()
    │                            │
```

### Messages de Création (CREATE)
```
🖥️ SYSTÈME                  🗄️ BASE
    │                            │
    │ ──────────────────────────►│  Créer_ticket()
    │                            │
    │ ◄───────────────────────── │  Confirmation()
    │                            │
```

### Messages Asynchrones (ASYNC)
```
🖥️ SYSTÈME                  👤 CLIENT
    │                            │
    │ ──────────────────────────►│  Notification()
    │                            │
```

## 🔗 Figure 3 : Relations entre Acteurs

### Relation Client ↔ Système
```
┌─────────┐                 ┌─────────────┐
│   👤    │                 │     🖥️      │
│ Client  │◄────────────────►│  Système    │
│         │                 │  de gestion │
└─────────┘                 └─────────────┘
```

### Relation Système ↔ Base de données
```
┌─────────────┐             ┌─────────┐
│     🖥️      │             │   🗄️    │
│  Système    │◄────────────►│  Base   │
│  de gestion │             │  de     │
└─────────────┘             │ données │
                            └─────────┘
```

### Relation Système → Client (Notifications)
```
┌─────────────┐             ┌─────────┐
│     🖥️      │             │   👤    │
│  Système    │─────────────►│ Client │
│  de gestion │             │         │
└─────────────┘             └─────────┘
```

## 📊 Figure 4 : Phases du Processus

### Phase 1 : Demande de Ticket
```
👤 CLIENT    🖥️ SYSTÈME    🗄️ BASE
    │            │            │
    │───1───────►│            │
    │            │───2───────►│
    │            │            │
    │            │◄───3───────│
    │            │            │
    │            │───4───────►│
    │            │            │
    │            │───5───────►│
    │            │            │
    │            │───6───────►│
    │            │            │
    │◄───7───────│            │
    │            │            │
```

### Phase 2 : Génération de Ticket
```
👤 CLIENT    🖥️ SYSTÈME    🗄️ BASE
    │            │            │
    │            │───8───────►│
    │            │            │
    │            │───9───────►│
    │            │            │
    │            │◄───10──────│
    │            │            │
    │            │───11──────►│
    │            │            │
    │◄───12──────│            │
    │            │            │
    │            │───13──────►│
    │            │            │
```

## 🎨 Figure 5 : Légende des Symboles

```
Symboles utilisés :
👤 = Client (utilisateur final)
🖥️ = Système de gestion (app_ticket)
🗄️ = Base de données (Firebase Firestore)

Types de flèches :
──► = Message synchrone (SYNC)
◄── = Message de retour (RETURN)
──► = Message de création (CREATE)
──► = Message asynchrone (ASYNC)

Couleurs (version graphique) :
🔵 Bleu = Client
🟠 Orange = Système de gestion
🔴 Rouge = Base de données
```

## 📋 Figure 6 : Résumé des Interactions

```
ÉTAPES CLÉS :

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
```

## 🎯 Figure 7 : Flux Simplifié

```
👤 CLIENT                    🖥️ SYSTÈME                    🗄️ BASE
                                 DE GESTION                 DE DONNÉES

    ┌─────────┐                 ┌─────────────┐            ┌─────────┐
    │   👤    │                 │     🖥️      │            │   🗄️    │
    │ Client  │                 │  Système    │            │  Base   │
    │         │                 │  de gestion │            │  de     │
    └─────────┘                 └─────────────┘            │ données │
         │                            │                   └─────────┘
         │ 1. Demande                 │                        │
         │ ──────────────────────────►│                        │
         │                            │                        │
         │                            │ 2. Validation          │
         │                            │ ─────────────────────►│
         │                            │                        │
         │                            │ 3. Récupération        │
         │                            │ ─────────────────────►│
         │                            │                        │
         │                            │ 4. Données             │
         │                            │ ◄─────────────────────│
         │                            │                        │
         │ 5. Confirmation            │                        │
         │ ◄─────────────────────────│                        │
         │                            │                        │
         │                            │ 6. Génération          │
         │                            │ ─────────────────────►│
         │                            │                        │
         │                            │ 7. Création            │
         │                            │ ─────────────────────►│
         │                            │                        │
         │                            │ 8. Confirmation        │
         │                            │ ◄─────────────────────│
         │                            │                        │
         │ 9. Notification            │                        │
         │ ◄─────────────────────────│                        │
         │                            │                        │
```

## 🎨 Points Clés du Schéma

### ✅ Avantages
- **Visuel simple** : Facile à comprendre
- **Séquentiel** : Ordre des opérations clair
- **Complet** : Toutes les interactions représentées
- **Modulaire** : Phases séparées

### 📊 Caractéristiques
- **3 acteurs** : Client, Système, Base de données
- **13 étapes** : Processus complet
- **4 types de messages** : SYNC, RETURN, CREATE, ASYNC
- **2 phases** : Demande et Génération

### 🔄 Flux Logique
1. **Client** initie la demande
2. **Système** valide et traite
3. **Base** stocke les données
4. **Système** confirme au client
5. **Système** génère le ticket
6. **Client** reçoit la notification

Ce schéma visuel simple offre une représentation claire et concise des interactions entre le Client et le Système_de_gestion pour les cas d'utilisation `Demande_tickets` et `generer_tickets`. 