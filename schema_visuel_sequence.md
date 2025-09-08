# Schéma Visuel du Diagramme de Séquence
## Client ↔ Système_de_gestion (Demande_tickets et generer_tickets)

## 📊 Schéma Principal - Flux Complet

```
┌─────────────┐    ┌─────────────────────┐    ┌─────────────────┐
│    👤       │    │    🖥️ Système_de     │    │    🗄️ Base de   │
│   Client    │    │     gestion         │    │    Données      │
│             │    │   (app_ticket)       │    │                 │
└─────────────┘    └─────────────────────┘    └─────────────────┘
       │                       │                       │
       │                       │                       │
       │ 1. Demande_tickets    │                       │
       │    ("Versement")      │                       │
       │ ─────────────────────►│                       │
       │                       │                       │
       │                       │ 2. Valider_type_service│
       │                       │ ─────────────────────►│
       │                       │                       │
       │                       │ 3. Récupérer_tickets  │
       │                       │ ─────────────────────►│
       │                       │                       │
       │                       │ 4. Liste_tickets      │
       │                       │ ◄─────────────────────│
       │                       │                       │
       │                       │ 5. Calculer_numéro    │
       │                       │ ─────────────────────►│
       │                       │                       │
       │                       │ 6. Déterminer_statut  │
       │                       │ ─────────────────────►│
       │                       │                       │
       │ 7. Confirmation       │                       │
       │    (numéro_ticket)    │                       │
       │ ◄─────────────────────│                       │
       │                       │                       │
       │                       │ 8. generer_tickets    │
       │                       │ ─────────────────────►│
       │                       │                       │
       │                       │ 9. Créer_ticket       │
       │                       │ ─────────────────────►│
       │                       │                       │
       │                       │ 10. Confirmation_création│
       │                       │ ◄─────────────────────│
       │                       │                       │
       │                       │ 11. Mettre_à_jour     │
       │                       │ ─────────────────────►│
       │                       │                       │
       │ 12. Notification      │                       │
       │    ("Ticket généré")  │                       │
       │ ◄─────────────────────│                       │
       │                       │                       │
       │                       │ 13. Finaliser         │
       │                       │ ─────────────────────►│
       │                       │                       │
```

## 🔵 Types de Messages - Schéma Visuel

### Messages Synchrones (SYNC)
```
👤 Client                    🖥️ Système_de_gestion
    │                            │
    │ ──────────────────────────►│  Demande_tickets()
    │                            │
    │ ◄───────────────────────── │  Confirmation()
    │                            │
```

### Messages de Retour (RETURN)
```
🗄️ Base de Données          🖥️ Système_de_gestion
    │                            │
    │ ◄───────────────────────── │  Requête()
    │                            │
    │ ──────────────────────────►│  Données_retournées()
    │                            │
```

### Messages de Création (CREATE)
```
🖥️ Système_de_gestion      🗄️ Base de Données
    │                            │
    │ ──────────────────────────►│  Créer_ticket()
    │                            │
    │ ◄───────────────────────── │  Confirmation_création()
    │                            │
```

### Messages Asynchrones (ASYNC)
```
🖥️ Système_de_gestion      👤 Client
    │                            │
    │ ──────────────────────────►│  Notification()
    │                            │
```

## 🔗 Relations - Schéma Visuel

### Relation 1 : Client → Système_de_gestion
```
┌─────────────┐    ┌─────────────────────┐
│    👤       │    │    🖥️ Système_de     │
│   Client    │    │     gestion         │
│             │    │   (app_ticket)       │
└─────────────┘    └─────────────────────┘
       │                       │
       │ Demande_tickets()     │
       │ ─────────────────────►│
       │                       │
       │ Confirmation()        │
       │ ◄─────────────────────│
       │                       │
```

### Relation 2 : Système_de_gestion → Base de données
```
┌─────────────────────┐    ┌─────────────────┐
│    🖥️ Système_de     │    │    🗄️ Base de   │
│     gestion         │    │    Données      │
│   (app_ticket)       │    │                 │
└─────────────────────┘    └─────────────────┘
       │                       │
       │ Récupérer_tickets()   │
       │ ─────────────────────►│
       │                       │
       │ Liste_tickets         │
       │ ◄─────────────────────│
       │                       │
       │ Créer_ticket()        │
       │ ─────────────────────►│
       │                       │
       │ Confirmation_création │
       │ ◄─────────────────────│
       │                       │
```

### Relation 3 : Système_de_gestion → Client (Notifications)
```
┌─────────────────────┐    ┌─────────────┐
│    🖥️ Système_de     │    │    👤       │
│     gestion         │    │   Client    │
│   (app_ticket)       │    │             │
└─────────────────────┘    └─────────────┘
       │                       │
       │ distribier_notification()│
       │ ─────────────────────►│
       │                       │
```

## 📊 Flux Intégré - Schéma Complet

```
┌─────────────┐    ┌─────────────────────┐    ┌─────────────────┐
│    👤       │    │    🖥️ Système_de     │    │    🗄️ Base de   │
│   Client    │    │     gestion         │    │    Données      │
│             │    │   (app_ticket)       │    │                 │
└─────────────┘    └─────────────────────┘    └─────────────────┘
       │                       │                       │
       │ 1. Demande_tickets    │                       │
       │ ─────────────────────►│                       │
       │                       │                       │
       │                       │ 2. Valider_type_service│
       │                       │ ─────────────────────►│
       │                       │                       │
       │                       │ 3. Récupérer_tickets  │
       │                       │ ─────────────────────►│
       │                       │                       │
       │                       │ 4. Liste_tickets      │
       │                       │ ◄─────────────────────│
       │                       │                       │
       │                       │ 5. Calculer_numéro    │
       │                       │ ─────────────────────►│
       │                       │                       │
       │                       │ 6. Déterminer_statut  │
       │                       │ ─────────────────────►│
       │                       │                       │
       │ 7. Confirmation       │                       │
       │ ◄─────────────────────│                       │
       │                       │                       │
       │                       │ 8. generer_tickets    │
       │                       │ ─────────────────────►│
       │                       │                       │
       │                       │ 9. Créer_ticket       │
       │                       │ ─────────────────────►│
       │                       │                       │
       │                       │ 10. Confirmation_création│
       │                       │ ◄─────────────────────│
       │                       │                       │
       │                       │ 11. Mettre_à_jour     │
       │                       │ ─────────────────────►│
       │                       │                       │
       │ 12. Notification      │                       │
       │ ◄─────────────────────│                       │
       │                       │                       │
       │                       │ 13. Finaliser         │
       │                       │ ─────────────────────►│
       │                       │                       │
```

## 🎨 Légende des Éléments Visuels

### Symboles Utilisés
- **👤** : Client (utilisateur final)
- **🖥️** : Système_de_gestion (application app_ticket)
- **🗄️** : Base de données (Firebase Firestore)

### Types de Flèches
- **─►** : Message synchrone (SYNC)
- **◄─** : Message de retour (RETURN)
- **─►** : Message de création (CREATE)
- **─►** : Message asynchrone (ASYNC)

### Couleurs (dans la version graphique)
- **Bleu** : Client
- **Orange** : Système_de_gestion
- **Rouge** : Base de données

## 📋 Phases du Processus

### Phase 1 : Demande de Ticket (Étapes 1-7)
```
┌─────────────┐    ┌─────────────────────┐    ┌─────────────────┐
│    👤       │    │    🖥️ Système_de     │    │    🗄️ Base de   │
│   Client    │    │     gestion         │    │    Données      │
└─────────────┘    └─────────────────────┘    └─────────────────┘
       │                       │                       │
       │ 1. Demande_tickets    │                       │
       │ ─────────────────────►│                       │
       │                       │                       │
       │                       │ 2-6. Validation &     │
       │                       │    Calcul interne     │
       │                       │                       │
       │                       │ 3. Récupérer_tickets  │
       │                       │ ─────────────────────►│
       │                       │                       │
       │                       │ 4. Liste_tickets      │
       │                       │ ◄─────────────────────│
       │                       │                       │
       │ 7. Confirmation       │                       │
       │ ◄─────────────────────│                       │
       │                       │                       │
```

### Phase 2 : Génération de Ticket (Étapes 8-13)
```
┌─────────────┐    ┌─────────────────────┐    ┌─────────────────┐
│    👤       │    │    🖥️ Système_de     │    │    🗄️ Base de   │
│   Client    │    │     gestion         │    │    Données      │
└─────────────┘    └─────────────────────┘    └─────────────────┘
       │                       │                       │
       │                       │ 8. generer_tickets    │
       │                       │ ─────────────────────►│
       │                       │                       │
       │                       │ 9. Créer_ticket       │
       │                       │ ─────────────────────►│
       │                       │                       │
       │                       │ 10. Confirmation_création│
       │                       │ ◄─────────────────────│
       │                       │                       │
       │                       │ 11-13. Finalisation   │
       │                       │ ─────────────────────►│
       │                       │                       │
       │ 12. Notification      │                       │
       │ ◄─────────────────────│                       │
       │                       │                       │
```

## 🎯 Résumé du Schéma

### Points Clés
1. **Flux séquentiel** : Les interactions se déroulent dans un ordre logique
2. **Séparation des phases** : Demande (1-7) et Génération (8-13)
3. **Types de messages** : SYNC, RETURN, CREATE, ASYNC
4. **Acteurs clairs** : Client, Système_de_gestion, Base de données

### Avantages du Schéma
- **Visuel simple** : Facile à comprendre
- **Séquentiel** : Ordre des opérations clair
- **Complet** : Toutes les interactions représentées
- **Modulaire** : Phases séparées et réutilisables

Ce schéma visuel offre une représentation claire et concise des interactions entre le Client et le Système_de_gestion pour les cas d'utilisation `Demande_tickets` et `generer_tickets`. 