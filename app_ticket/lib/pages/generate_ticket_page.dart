import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../services/firestore_service.dart';

class GenerateTicketPage extends StatefulWidget {
  const GenerateTicketPage({Key? key}) : super(key: key);

  @override
  State<GenerateTicketPage> createState() => _GenerateTicketPageState();
}

class _GenerateTicketPageState extends State<GenerateTicketPage> {
  bool _loading = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Générer un ticket')),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF9C4), Color(0xFFFFEB3B)], // jaune clair à jaune vif
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_error != null) ...[
                  Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 18),
                ],
                _loading
                    ? const CircularProgressIndicator()
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _loading ? null : _generateTicket,
                            icon: const Icon(Icons.sports_soccer, color: Colors.white),
                            label: const Text('Versement', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF388e3c), // vert pelouse
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              elevation: 8,
                              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                            ),
                          ),
                          const SizedBox(width: 32),
                          ElevatedButton.icon(
                            onPressed: null, // Le bouton Retrait ne fait rien pour l'instant
                            icon: const Icon(Icons.sports_soccer, color: Colors.white),
                            label: const Text('Retrait', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1976d2), // bleu vif
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              elevation: 8,
                              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                            ),
                          ),
                        ],
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _generateTicket() async {
    setState(() { _loading = true; _error = null; });
    try {
      // Supprimer les tickets de plus de 24h avant de générer un nouveau ticket
      await FirestoreService().deleteTicketsOlderThan24h();
      final tickets = await FirestoreService().getTickets().first;
      final numeros = tickets.map((t) => t.numero).toList();
      int numero = numeros.isEmpty ? 1 : (numeros.reduce((a, b) => a > b ? a : b) + 1);
      String status = numero == 1 ? 'en_cours' : 'attente';
      final ticket = Ticket(
        id: '',
        numero: numero,
        description: '', // ou une description par défaut
        status: status,
        createdAt: DateTime.now(),
        appName: 'App_ticket',
      );
      await FirestoreService().addTicket(ticket);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ticket généré !')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() { _error = 'Erreur : $e'; });
    }
    setState(() { _loading = false; });
  }
} 