import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ticket.dart';
import 'notification_service.dart';

class FirestoreService {
  final CollectionReference ticketsCollection = FirebaseFirestore.instance.collection('tickets');

  Stream<List<Ticket>> getTickets() {
    return ticketsCollection.snapshots().map((snapshot) =>
      snapshot.docs.map((doc) => Ticket.fromMap(doc.data() as Map<String, dynamic>, id: doc.id)).toList()
    );
  }

  Future<void> addTicket(Ticket ticket) async {
    final data = ticket.toMap();
    data.remove('id'); // Firestore gère l'id automatiquement
    await ticketsCollection.add(data);
  }

  Future<void> deleteAllTickets() async {
    final snapshot = await ticketsCollection.get();
    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  Future<void> updateTicketStatus(String ticketId, String newStatus) async {
    await ticketsCollection.doc(ticketId).update({'status': newStatus});
    
    // Si le statut passe à "en_cours", déclencher les notifications
    if (newStatus == 'en_cours') {
      await NotificationService().checkAndSendNotifications();
    }
  }

  Future<Ticket?> getTicketById(String id) async {
    final doc = await ticketsCollection.doc(id).get();
    if (doc.exists) {
      return Ticket.fromMap(doc.data() as Map<String, dynamic>, id: doc.id);
    }
    return null;
  }

  /// Supprime tous les tickets après 24h
  Future<void> cleanupOldTickets() async {
    try {
      final yesterday = DateTime.now().subtract(Duration(hours: 24));
      final querySnapshot = await ticketsCollection
          .where('createdAt', isLessThan: yesterday)
          .get();

      for (var doc in querySnapshot.docs) {
        await doc.reference.delete();
      }

      print('✅ Nettoyage des anciens tickets terminé');
    } catch (e) {
      print('❌ Erreur lors du nettoyage des tickets: $e');
    }
  }

  /// Réinitialise la numérotation des tickets (commence à 1)
  Future<void> resetTicketNumbering() async {
    try {
      final snapshot = await ticketsCollection.get();
      int newNumber = 1;
      
      for (var doc in snapshot.docs) {
        await doc.reference.update({'numero': newNumber});
        newNumber++;
      }
      
      print('✅ Numérotation des tickets réinitialisée');
    } catch (e) {
      print('❌ Erreur lors de la réinitialisation de la numérotation: $e');
    }
  }

  Future<void> deleteTicketsOlderThan24h() async {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(hours: 24));
    final snapshot = await ticketsCollection
        .where('createdAt', isLessThan: Timestamp.fromDate(yesterday))
        .get();
    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
} 