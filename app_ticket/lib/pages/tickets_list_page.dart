import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../services/firestore_service.dart';

class TicketsListPage extends StatelessWidget {
  const TicketsListPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Liste des tickets'),
      ),
      body: StreamBuilder<List<Ticket>>(
        stream: FirestoreService().getTickets(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Aucun ticket.'));
          }
          final tickets = snapshot.data!..sort((a, b) => a.numero.compareTo(b.numero));
          // Trouver le premier ticket non terminé
          int firstNonTermineIndex = tickets.indexWhere((t) => t.status != 'termine');
          return ListView.builder(
            itemCount: tickets.length,
            itemBuilder: (context, index) {
              final ticket = tickets[index];
              String statutAffiche;
            
              
              Color badgeColor;
              // Logique dynamique
              if (ticket.status == 'termine') {
                statutAffiche = 'Terminé';
                badgeColor = Colors.green;
              } else if (index == firstNonTermineIndex && firstNonTermineIndex != -1) {
                statutAffiche = 'En cours';
                badgeColor = Colors.orange;
              } else {
                statutAffiche = 'En attente';
                badgeColor = Colors.blue;
              }
              return ListTile(
                title: Text('Ticket n°${ticket.numero}'),
                subtitle: Text('Créé le : ${ticket.createdAt.toLocal().toString().substring(0, 16)}'),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    statutAffiche,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/ticket-detail',
                    arguments: ticket,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
} 