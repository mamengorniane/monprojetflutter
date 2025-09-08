import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../services/firestore_service.dart';

class TicketDetailPage extends StatefulWidget {
  const TicketDetailPage({Key? key}) : super(key: key);

  @override
  State<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends State<TicketDetailPage> {
  bool _loading = false;
  Ticket? _ticket;
  bool _fetching = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ticket == null && !_fetching) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Ticket) {
        setState(() => _ticket = args);
      } else {
        // Essayer de récupérer l'id du ticket depuis l'URL (hash ou query)
        final uri = Uri.base;
        String? ticketId;
        if (uri.queryParameters['id'] != null) {
          ticketId = uri.queryParameters['id'];
        } else if (uri.fragment.isNotEmpty) {
          // Exemple: #/ticket-detail?id=xxxx
          final fragUri = Uri.parse(uri.fragment.replaceFirst(RegExp(r'^/'), ''));
          ticketId = fragUri.queryParameters['id'];
        }
        if (ticketId != null) {
          _fetching = true;
          FirestoreService().getTicketById(ticketId).then((ticket) {
            setState(() {
              _ticket = ticket;
              _fetching = false;
              if (ticket == null) _error = 'Ticket introuvable.';
            });
          }).catchError((e) {
            setState(() {
              _error = 'Erreur lors du chargement du ticket.';
              _fetching = false;
            });
          });
        } else {
          setState(() => _error = 'Aucun ticket sélectionné ou argument invalide.');
        }
      }
    }
  }

  Future<void> _updateStatus(Ticket ticket, String newStatus) async {
    setState(() => _loading = true);
    try {
      await FirestoreService().updateTicketStatus(ticket.id, newStatus);
      if (mounted) {
        setState(() {}); // Pour rafraîchir l'affichage
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Statut mis à jour : $newStatus')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e')),
        );
      }
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_fetching) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(body: Center(child: Text(_error!)));
    }
    final ticket = _ticket;
    if (ticket == null) {
      return const Scaffold(
        body: Center(child: Text('Aucun ticket sélectionné ou argument invalide.')),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Détail du ticket')),
      body: FutureBuilder<List<Ticket>>(
        future: FirestoreService().getTickets().first,
        builder: (context, snapshot) {
          final tickets = snapshot.data ?? [];
          final ticketsDevant = tickets.where((t) => t.numero < ticket.numero && t.status != 'termine').length;
          return Center(
            child: Card(
              elevation: 10,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      ticket.status == 'en_cours'
                          ? Icons.sports_soccer
                          : ticket.status == 'termine'
                              ? Icons.emoji_events
                              : Icons.hourglass_bottom,
                      size: 48,
                      color: ticket.status == 'en_cours'
                          ? Colors.orange
                          : ticket.status == 'termine'
                              ? Colors.green
                              : Colors.blue,
                    ),
                    const SizedBox(height: 18),
                    Text('Ticket n°${ticket.numero}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Application : ${ticket.appName}', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 18)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: ticket.status == 'en_cours'
                                ? Colors.orange
                                : ticket.status == 'termine'
                                    ? Colors.green
                                    : Colors.blue,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            ticket.status == 'en_cours'
                                ? 'En cours'
                                : ticket.status == 'termine'
                                    ? 'Terminé'
                                    : 'En attente',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text('Créé le : ${ticket.createdAt.toLocal().toString().substring(0, 16)}', style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 24),
                    if (ticket.status == 'attente') ...[
                      Icon(Icons.people, color: Colors.blueGrey, size: 32),
                      const SizedBox(height: 8),
                      Text(
                        ticketsDevant == 0
                            ? "C'est bientôt votre tour !"
                            : 'Il y a $ticketsDevant personne${ticketsDevant > 1 ? 's' : ''} devant vous.',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.blueGrey),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                    ] else if (ticket.status == 'en_cours') ...[
                      Text(
                        "C'est votre tour !",
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange),
                      ),
                      const SizedBox(height: 18),
                    ] else if (ticket.status == 'termine') ...[
                      Text(
                        "Merci d'avoir patienté. Votre ticket est terminé.",
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.green),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (ticket.status == 'en_cours') ...[
                          _StatusButton(
                            label: 'Terminé',
                            isSelected: false,
                            onTap: _loading ? null : () async {
                              await _updateStatus(ticket, 'termine');
                              // Après avoir terminé ce ticket, passer le suivant à en_cours
                              final tickets = await FirestoreService().getTickets().first;
                              final sorted = tickets.where((t) => t.status != 'termine').toList()
                                ..sort((a, b) => a.numero.compareTo(b.numero));
                              Ticket? next;
                              try {
                                next = sorted.firstWhere((t) => t.numero > ticket.numero);
                              } catch (_) {
                                next = null;
                              }
                              if (next != null) {
                                await FirestoreService().updateTicketStatus(next.id, 'en_cours');
                              }
                            },
                          ),
                        ]
                        // Aucun bouton pour les tickets en attente ou terminé
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  const _StatusButton({required this.label, required this.isSelected, this.onTap});

  @override
  Widget build(BuildContext context) {
    Color? backgroundColor;
    Color? foregroundColor;
    if (isSelected) {
      if (label == 'En attente') {
        backgroundColor = Colors.blue;
        foregroundColor = Colors.white;
      } else if (label == 'En cours') {
        backgroundColor = Colors.orange;
        foregroundColor = Colors.white;
      } else if (label == 'Terminé') {
        backgroundColor = Colors.green;
        foregroundColor = Colors.white;
      }
    } else {
      backgroundColor = Colors.grey[300];
      foregroundColor = Colors.black;
    }
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      ),
      child: Text(label),
    );
  }
} 