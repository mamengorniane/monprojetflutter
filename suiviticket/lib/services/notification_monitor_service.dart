import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification_service.dart';

class NotificationMonitorService {
  final NotificationService _notificationService = NotificationService();
  final CollectionReference ticketsCollection = FirebaseFirestore.instance.collection('tickets');
  Timer? _monitorTimer;
  StreamSubscription<QuerySnapshot>? _ticketsSubscription;
  Timer? _cleanupTimer;
  Timer? _ticketCleanupTimer;

  /// Démarre la surveillance automatique des tickets
  void startMonitoring() {
    print('🔍 Démarrage de la surveillance des notifications...');
    
    // Surveiller les changements dans la collection tickets
    _ticketsSubscription = ticketsCollection
        .where('appName', isEqualTo: 'App_ticket')
        .where('status', whereIn: ['attente', 'en_cours'])
        .snapshots()
        .listen((snapshot) {
      _processTicketsChanges(snapshot);
    });

    // Vérifier périodiquement les notifications (toutes les 30 secondes)
    _monitorTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkAndSendNotifications();
    });

    // Nettoyer les anciennes notifications toutes les heures
    _cleanupTimer = Timer.periodic(const Duration(hours: 1), (timer) {
      cleanupOldNotifications();
    });

    // Nettoyer les anciens tickets toutes les heures
    _ticketCleanupTimer = Timer.periodic(const Duration(hours: 1), (timer) {
      _cleanupOldTickets();
    });
  }

  /// Arrête la surveillance
  void stopMonitoring() {
    print('🛑 Arrêt de la surveillance des notifications...');
    _monitorTimer?.cancel();
    _ticketsSubscription?.cancel();
    _cleanupTimer?.cancel();
    _ticketCleanupTimer?.cancel();
  }

  /// Traite les changements dans les tickets
  void _processTicketsChanges(QuerySnapshot snapshot) {
    final tickets = snapshot.docs
        .map((doc) => doc.data() as Map<String, dynamic>)
        .toList();

    // Trier par numéro pour maintenir l'ordre de la file
    tickets.sort((a, b) => a['numero'].compareTo(b['numero']));

    // Identifier le ticket en cours (premier non terminé)
    int? ticketEnCours = null;
    List<int> ticketsEnAttente = [];

    for (var ticket in tickets) {
      if (ticket['status'] == 'en_cours') {
        ticketEnCours = ticket['numero'];
        break;
      } else if (ticket['status'] == 'attente') {
        ticketsEnAttente.add(ticket['numero']);
      }
    }

    // Envoyer des notifications basées sur la position
    _sendPositionBasedNotifications(ticketsEnAttente, ticketEnCours);
  }

  /// Envoie des notifications basées sur la position dans la file
  void _sendPositionBasedNotifications(List<int> ticketsEnAttente, int? ticketEnCours) {
    for (int i = 0; i < ticketsEnAttente.length; i++) {
      int numeroTicket = ticketsEnAttente[i];
      int position = i + 1; // Position 1-based
      int totalEnAttente = ticketsEnAttente.length;

      // Déterminer le message selon la position
      String message = _generatePositionMessage(position, totalEnAttente);
      
      // Envoyer la notification
      _notificationService.sendNotification(numeroTicket, message);
    }
  }

  /// Génère un message selon la position dans la file
  String _generatePositionMessage(int position, int totalEnAttente) {
    if (position == 1) {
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

  /// Vérifie et envoie des notifications pour tous les tickets en attente
  Future<void> _checkAndSendNotifications() async {
    try {
      await _notificationService.checkAndSendNotifications();
    } catch (e) {
      print('❌ Erreur lors de la vérification des notifications: $e');
    }
  }

  /// Force une vérification immédiate des notifications
  Future<void> forceCheck() async {
    await _checkAndSendNotifications();
  }

  /// Nettoie les anciennes notifications
  Future<void> cleanupOldNotifications() async {
    try {
      await _notificationService.cleanupOldNotifications();
    } catch (e) {
      print('❌ Erreur lors du nettoyage des notifications: $e');
    }
  }

  /// Nettoie les anciens tickets (plus de 24h)
  Future<void> _cleanupOldTickets() async {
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
} 