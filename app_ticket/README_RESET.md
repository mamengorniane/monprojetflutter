# Réinitialisation Automatique des Tickets

## Fonctionnalité

L'application `app_ticket` inclut maintenant une fonctionnalité de réinitialisation automatique des tickets toutes les 24 heures. Cette fonctionnalité permet de :

- Réinitialiser automatiquement tous les tickets générés toutes les 24 heures
- Afficher les informations de réinitialisation sur la page d'accueil
- Permettre une réinitialisation manuelle si nécessaire

## Configuration Requise

### 1. Ajouter la dépendance shared_preferences

Ajoutez la dépendance suivante dans votre fichier `pubspec.yaml` :

```yaml
dependencies:
  flutter:
    sdk: flutter
  # ... autres dépendances existantes
  shared_preferences: ^2.2.2
```

### 2. Installer les dépendances

Exécutez la commande suivante pour installer les nouvelles dépendances :

```bash
flutter pub get
```

## Fonctionnalités Implémentées

### Service de Réinitialisation Automatique (`AutoResetService`)

- **Réinitialisation automatique** : Vérifie toutes les heures si 24 heures se sont écoulées depuis la dernière réinitialisation
- **Stockage persistant** : Utilise `SharedPreferences` pour stocker la date de la dernière réinitialisation
- **Réinitialisation manuelle** : Permet de forcer une réinitialisation immédiate
- **Informations de timing** : Fournit des méthodes pour obtenir la date de dernière réinitialisation et le temps restant

### Widget d'Information (`ResetInfoWidget`)

- **Affichage en temps réel** : Montre la date de la dernière réinitialisation
- **Compte à rebours** : Affiche le temps restant jusqu'à la prochaine réinitialisation
- **Bouton de réinitialisation manuelle** : Permet de réinitialiser immédiatement tous les tickets
- **Actualisation automatique** : Met à jour les informations toutes les minutes

## Utilisation

### Réinitialisation Automatique

La réinitialisation automatique se fait en arrière-plan sans intervention de l'utilisateur. Le service :

1. Vérifie toutes les heures si 24 heures se sont écoulées
2. Supprime automatiquement tous les tickets de la base de données
3. Enregistre la nouvelle date de réinitialisation

### Réinitialisation Manuelle

Pour réinitialiser manuellement tous les tickets :

1. Ouvrez l'application
2. Sur la page d'accueil, vous verrez une carte "Réinitialisation automatique"
3. Cliquez sur le bouton "Réinitialiser maintenant"
4. Tous les tickets seront supprimés immédiatement

### Affichage des Informations

La page d'accueil affiche maintenant :

- La date et l'heure de la dernière réinitialisation
- Le temps restant jusqu'à la prochaine réinitialisation automatique
- Un bouton pour déclencher une réinitialisation manuelle

## Structure des Fichiers

```
app_ticket/lib/
├── services/
│   ├── auto_reset_service.dart    # Service de réinitialisation automatique
│   └── firestore_service.dart     # Service Firestore existant
├── widgets/
│   └── reset_info_widget.dart     # Widget d'affichage des informations
└── main.dart                      # Point d'entrée modifié
```

## Notes Techniques

- Le service utilise un pattern Singleton pour garantir une seule instance
- Les vérifications se font toutes les heures pour optimiser les performances
- Les erreurs de réinitialisation sont loggées dans la console
- Le service est initialisé au démarrage de l'application dans `main.dart`

## Dépannage

### Problème : La réinitialisation ne fonctionne pas

1. Vérifiez que la dépendance `shared_preferences` est bien installée
2. Vérifiez les logs de la console pour les erreurs
3. Assurez-vous que l'application a les permissions nécessaires

### Problème : Les informations ne s'affichent pas

1. Vérifiez que le widget `ResetInfoWidget` est bien inclus dans la page d'accueil
2. Vérifiez la connexion à Firebase
3. Redémarrez l'application

## Personnalisation

Vous pouvez modifier l'intervalle de réinitialisation en changeant la valeur dans `auto_reset_service.dart` :

```dart
// Pour changer l'intervalle de 24 heures à 12 heures par exemple
if (now.difference(lastReset).inHours >= 12) {
  await _performReset();
}
``` 