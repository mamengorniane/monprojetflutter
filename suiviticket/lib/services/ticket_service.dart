import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification_service.dart';

class TicketService {
  final CollectionReference ticketsCollection = FirebaseFirestore.instance.collection('tickets');
  final NotificationService _notificationService = NotificationService();

  /// Vérifie si un numéro de ticket existe et est valide
  Future<Map<String, dynamic>> verifierTicket(int numeroTicket) async {
    try {
      // Recherche du ticket par numéro
      final querySnapshot = await ticketsCollection
          .where('numero', isEqualTo: numeroTicket)
          .where('appName', isEqualTo: 'App_ticket')
          .get();

      if (querySnapshot.docs.isEmpty) {
        return {
          'existe': false,
          'message': 'Ticket non trouvé dans la base de données.',
          'ticket': null,
        };
      }

      final ticketData = querySnapshot.docs.first.data() as Map<String, dynamic>;
      final status = ticketData['status'] as String? ?? 'inconnu';

      // Vérification du statut du ticket
      if (status == 'termine') {
        return {
          'existe': false,
          'message': 'Ce ticket a déjà été traité.',
          'ticket': ticketData,
        };
      }

      if (status == 'annule') {
        return {
          'existe': false,
          'message': 'Ce ticket a été annulé.',
          'ticket': ticketData,
        };
      }

      return {
        'existe': true,
        'message': 'Ticket valide.',
        'ticket': ticketData,
        'status': status,
      };
    } catch (e) {
      return {
        'existe': false,
        'message': 'Erreur de connexion à la base de données: $e',
        'ticket': null,
      };
    }
  }

  /// Met à jour le statut d'un ticket
  Future<bool> mettreAJourStatut(int numeroTicket, String nouveauStatut) async {
    try {
      final querySnapshot = await ticketsCollection
          .where('numero', isEqualTo: numeroTicket)
          .where('appName', isEqualTo: 'App_ticket')
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        await querySnapshot.docs.first.reference.update({
          'status': nouveauStatut,
        });
        
        // Envoyer une notification si le statut change vers "en_cours"
        if (nouveauStatut == 'en_cours') {
          await _notificationService.sendNotification(
            numeroTicket,
            "C'est votre tour ! Veuillez vous présenter au guichet."
          );
        }
        
        return true;
      }
      return false;
    } catch (e) {
      print('Erreur lors de la mise à jour du statut: $e');
      return false;
    }
  }

  /// Récupère la position d'un ticket dans la file d'attente
  Future<Map<String, dynamic>> getPositionTicket(int numeroTicket) async {
    try {
      // Récupère tous les tickets de l'app, puis filtre côté client
      final querySnapshot = await ticketsCollection
          .where('appName', isEqualTo: 'App_ticket')
          .get();

      final allTickets = querySnapshot.docs;
      
      if (allTickets.isEmpty) {
        return {
          'position': -1,
          'personnesDevant': 0,
          'message': 'Aucun ticket trouvé.',
        };
      }
      
      // Filtre les tickets en attente ou en cours et les trie par numéro
      final ticketsEnAttente = allTickets
          .map((doc) => doc.data() as Map<String, dynamic>)
          .where((ticket) => ticket['status'] == 'attente' || ticket['status'] == 'en_cours')
          .toList();
      
      // Trie par numéro
      ticketsEnAttente.sort((a, b) => (a['numero'] as int).compareTo(b['numero'] as int));
      
      if (ticketsEnAttente.isEmpty) {
        return {
          'position': -1,
          'personnesDevant': 0,
          'message': 'Aucun ticket en attente trouvé.',
        };
      }
      
      // Trouve la position du ticket
      for (int i = 0; i < ticketsEnAttente.length; i++) {
        if (ticketsEnAttente[i]['numero'] == numeroTicket) {
          return {
            'position': i + 1, // Position commence à 1
            'personnesDevant': i, // Nombre de personnes devant (position - 1)
            'totalEnAttente': ticketsEnAttente.length,
            'message': 'Position trouvée avec succès.',
          };
        }
      }
      
      // Ticket non trouvé dans la file d'attente
      return {
        'position': -1,
        'personnesDevant': 0,
        'message': 'Votre ticket n\'est pas dans la file d\'attente actuelle.',
      };
    } catch (e) {
      print('Erreur lors du calcul de la position: $e');
      return {
        'position': -1,
        'personnesDevant': 0,
        'message': 'Erreur lors du calcul de la position: $e',
      };
    }
  }
} 