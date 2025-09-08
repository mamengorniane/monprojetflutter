import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ticket.dart';

class NotificationService {
  final CollectionReference ticketsCollection = FirebaseFirestore.instance.collection('tickets');
  final CollectionReference notificationsCollection = FirebaseFirestore.instance.collection('notifications');

  /// Vérifie et envoie des notifications aux utilisateurs en attente
  Future<void> checkAndSendNotifications() async {
    try {
      // Récupérer tous les tickets
      final querySnapshot = await ticketsCollection
          .where('appName', isEqualTo: 'App_ticket')
          .orderBy('numero')
          .get();

      final tickets = querySnapshot.docs
          .map((doc) => Ticket.fromMap(doc.data() as Map<String, dynamic>, id: doc.id))
          .toList();

      if (tickets.isEmpty) return;

      // Trouver le premier ticket en cours
      final ticketEnCours = tickets.firstWhere(
        (t) => t.status == 'en_cours',
        orElse: () => tickets.first,
      );

      // Trouver les tickets en attente qui vont bientôt passer en cours
      final ticketsEnAttente = tickets.where((t) => t.status == 'attente').toList();
      
      // Notifier les 3 prochains tickets en attente
      final ticketsANotifier = ticketsEnAttente.take(3).toList();
      
      for (final ticket in ticketsANotifier) {
        await _sendNotificationToTicket(ticket);
      }

      print('✅ Notifications envoyées aux ${ticketsANotifier.length} prochains tickets');
    } catch (e) {
      print('❌ Erreur lors de l\'envoi des notifications: $e');
    }
  }

  /// Envoie une notification à un ticket spécifique
  Future<void> _sendNotificationToTicket(Ticket ticket) async {
    try {
      // Vérifier si une notification a déjà été envoyée pour ce ticket
      final existingNotification = await notificationsCollection
          .where('ticketId', isEqualTo: ticket.id)
          .where('type', isEqualTo: 'preparation')
          .get();

      if (existingNotification.docs.isNotEmpty) {
        // Notification déjà envoyée
        return;
      }

      // Créer la notification
      final notification = {
        'ticketId': ticket.id,
        'ticketNumero': ticket.numero,
        'type': 'preparation',
        'message': 'Votre tour approche ! Préparez-vous, vous serez bientôt appelé.',
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      };

      await notificationsCollection.add(notification);
      print('📢 Notification envoyée pour le ticket n°${ticket.numero}');
    } catch (e) {
      print('❌ Erreur lors de l\'envoi de la notification: $e');
    }
  }

  /// Récupère les notifications pour un ticket spécifique
  Stream<List<Map<String, dynamic>>> getNotificationsForTicket(String ticketId) {
    return notificationsCollection
        .where('ticketId', isEqualTo: ticketId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  ...doc.data() as Map<String, dynamic>,
                })
            .toList());
  }

  /// Marque une notification comme lue
  Future<void> markNotificationAsRead(String notificationId) async {
    await notificationsCollection.doc(notificationId).update({'read': true});
  }

  /// Supprime les anciennes notifications (plus de 24h)
  Future<void> cleanupOldNotifications() async {
    final yesterday = DateTime.now().subtract(const Duration(hours: 24));
    
    final oldNotifications = await notificationsCollection
        .where('createdAt', isLessThan: yesterday)
        .get();

    for (final doc in oldNotifications.docs) {
      await doc.reference.delete();
    }

    print('🧹 Nettoyage des anciennes notifications terminé');
  }
} 