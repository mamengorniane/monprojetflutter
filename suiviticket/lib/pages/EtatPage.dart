import 'package:flutter/material.dart';
import 'package:suiviticket/services/ticket_service.dart';

class EtatPage extends StatefulWidget {
  final Map<String, dynamic>? ticketData;

  const EtatPage({Key? key, this.ticketData}) : super(key: key);

  @override
  State<EtatPage> createState() => _EtatPageState();
}

class _EtatPageState extends State<EtatPage> {
  final TicketService _ticketService = TicketService();
  int? positionActuelle;
  int? personnesDevant;
  int? totalEnAttente;
  int? tempsEstime;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _chargerPosition();
  }

  Future<void> _chargerPosition() async {
    if (widget.ticketData == null) {
      setState(() {
        errorMessage = "Aucune donnée de ticket disponible.";
        isLoading = false;
      });
      return;
    }

    try {
      final numeroTicket = widget.ticketData!['numero'] as int;
      final resultat = await _ticketService.getPositionTicket(numeroTicket);
      
      if (mounted) {
        setState(() {
          if (resultat['position'] > 0) {
            positionActuelle = resultat['position'];
            personnesDevant = resultat['personnesDevant'];
            totalEnAttente = resultat['totalEnAttente'];
            // Estimation du temps : 5 minutes par personne devant
            tempsEstime = personnesDevant! * 5;
            errorMessage = null;
          } else {
            errorMessage = resultat['message'];
            positionActuelle = null;
            personnesDevant = null;
            totalEnAttente = null;
            tempsEstime = null;
          }
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = "Erreur lors du chargement de la position: $e";
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text("État de la demande"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // 🌈 Fond dégradé
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00C9FF), Color(0xFF92FE9D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // 🧊 Contenu scrollable
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: isLoading
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text("Chargement de la position..."),
                          ],
                        )
                      : errorMessage != null
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.error_outline, size: 50, color: Colors.red[800]),
                                SizedBox(height: 16),
                                Text(
                                  errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.red[800],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.queue, size: 50, color: Colors.blue[800]),
                                const SizedBox(height: 16),
                                Text(
                                  "Votre position actuelle",
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.grey[800],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "$positionActuelle",
                                  style: TextStyle(
                                    fontSize: 40,
                                    color: Colors.blue[900],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                
                                // Nombre de personnes devant
                                Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.orange[50],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.orange[200]!),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        "Personnes devant vous",
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.orange[800],
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        "$personnesDevant",
                                        style: TextStyle(
                                          fontSize: 28,
                                          color: Colors.orange[900],
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (totalEnAttente != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          "sur $totalEnAttente en attente",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.orange[700],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                
                                Text(
                                  "Temps estimé d'attente",
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey[700],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "$tempsEstime minutes",
                                  style: TextStyle(
                                    fontSize: 24,
                                    color: Colors.orange[800],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (widget.ticketData != null) ...[
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.blue[200]!),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.confirmation_number, color: Colors.blue[700], size: 20),
                                        SizedBox(width: 8),
                                        Text(
                                          "Ticket #${widget.ticketData!['numero']}",
                                          style: TextStyle(
                                            color: Colors.blue[700],
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () => Navigator.pop(context),
                                    icon: Icon(Icons.arrow_back),
                                    label: const Text("Retour"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blueAccent,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
