import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  final CollectionReference ticketsCollection = FirebaseFirestore.instance.collection('tickets');
  final CollectionReference notificationsCollection = FirebaseFirestore.instance.collection('notifications');

  /// Génère un message de notification basé sur la position dans la file
  String _generateNotificationMessage(int position, int totalEnAttente) {
    if (position <= 0) {
      return "C'est votre tour ! Veuillez vous présenter au guichet.";
    } else if (position == 1) {
      return "Vous êtes le prochain ! Préparez-vous, votre tour arrive bientôt.";
    } else if (position <= 3) {
      return "Vous êtes en position $position. Plus que quelques minutes d'attente.";
    } else if (position <= 5) {
      return "Vous êtes en position $position. Votre tour approche, soyez patient.";
    } else if (position <= 10) {
      return "Vous êtes en position $position sur $totalEnAttente. Attente estimée : ${position * 3} minutes.";
    } else {
      return "Vous êtes en position $position sur $totalEnAttente. Attente estimée : ${position * 3} minutes.";
    }
  }

  /// Calcule la position d'un ticket dans la file d'attente
  Future<int> _calculatePosition(int numeroTicket) async {
    try {
      final querySnapshot = await ticketsCollection
          .where('appName', isEqualTo: 'App_ticket')
          .where('status', whereIn: ['attente', 'en_cours'])
          .orderBy('numero')
          .get();

      final tickets = querySnapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();

      // Trouver l'index du ticket dans la liste triée
      int position = -1;
      for (int i = 0; i < tickets.length; i++) {
        if (tickets[i]['numero'] == numeroTicket) {
          position = i + 1; // Position 1-based
          break;
        }
      }

      return position;
    } catch (e) {
      print('Erreur lors du calcul de position: $e');
      return -1;
    }
  }

  /// Envoie une notification à un utilisateur spécifique
  Future<void> sendNotification(int numeroTicket, String message) async {
    try {
      // Vérifier s'il existe déjà une notification identique non lue
      final existing = await notificationsCollection
          .where('numeroTicket', isEqualTo: numeroTicket)
          .where('message', isEqualTo: message)
          .where('read', isEqualTo: false)
          .where('appName', isEqualTo: 'suiviticket')
          .get();
      if (existing.docs.isNotEmpty) {
        // Une notification identique existe déjà, ne rien faire
        return;
      }
      await notificationsCollection.add({
        'numeroTicket': numeroTicket,
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
        'appName': 'suiviticket',
      });
      print('✅ Notification envoyée pour le ticket $numeroTicket: $message');
    } catch (e) {
      print('❌ Erreur lors de l\'envoi de notification: $e');
    }
  }

  /// Vérifie et envoie des notifications pour tous les tickets en attente
  Future<void> checkAndSendNotifications() async {
    try {
      // Récupérer tous les tickets en attente
      final querySnapshot = await ticketsCollection
          .where('appName', isEqualTo: 'App_ticket')
          .where('status', isEqualTo: 'attente')
          .orderBy('numero')
          .get();

      final ticketsEnAttente = querySnapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();

      int totalEnAttente = ticketsEnAttente.length;

      // Traiter chaque ticket en attente
      for (Map<String, dynamic> ticket in ticketsEnAttente) {
        int numeroTicket = ticket['numero'];
        int position = await _calculatePosition(numeroTicket);
        
        if (position > 0) {
          String message = _generateNotificationMessage(position, totalEnAttente);
          await sendNotification(numeroTicket, message);
        }
      }

      print('✅ Vérification des notifications terminée pour $totalEnAttente tickets en attente');
    } catch (e) {
      print('❌ Erreur lors de la vérification des notifications: $e');
    }
  }

  /// Récupère les notifications pour un ticket spécifique
  Stream<QuerySnapshot> getNotificationsForTicket(int numeroTicket) {
    return notificationsCollection
        .where('numeroTicket', isEqualTo: numeroTicket)
        .where('appName', isEqualTo: 'suiviticket')
        .snapshots();
  }

  /// Marque une notification comme lue
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await notificationsCollection.doc(notificationId).update({
        'read': true,
      });
    } catch (e) {
      print('❌ Erreur lors du marquage de notification: $e');
    }
  }

  /// Supprime les anciennes notifications (plus de 24h)
  Future<void> cleanupOldNotifications() async {
    try {
      final yesterday = DateTime.now().subtract(Duration(hours: 24));
      final querySnapshot = await notificationsCollection
          .where('timestamp', isLessThan: yesterday)
          .get();

      for (var doc in querySnapshot.docs) {
        await doc.reference.delete();
      }

      print('✅ Nettoyage des anciennes notifications terminé');
    } catch (e) {
      print('❌ Erreur lors du nettoyage des notifications: $e');
    }
  }
} 