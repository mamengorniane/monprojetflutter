import 'package:flutter/material.dart';
import 'package:suiviticket/pages/HomePage.dart';
import 'package:suiviticket/services/ticket_service.dart';

class TicketVerificationPage extends StatefulWidget {
  @override
  State<TicketVerificationPage> createState() => _TicketVerificationPageState();
}

class _TicketVerificationPageState extends State<TicketVerificationPage> {
  final TextEditingController ticketController = TextEditingController();
  final TicketService _ticketService = TicketService();
  String? errorMessage;
  bool isLoading = false;

  void _verifierTicket() async {
    String numeroTicketStr = ticketController.text.trim();

    if (numeroTicketStr.isEmpty) {
      setState(() {
        errorMessage = "Veuillez saisir votre numéro de ticket.";
      });
      return;
    }

    // Vérification du format (doit être un nombre positif de 1 à 3 chiffres)
    if (!RegExp(r'^\d{1,3}$').hasMatch(numeroTicketStr)) {
      setState(() {
        errorMessage = "Le numéro de ticket doit contenir 1 à 3 chiffres (ex: 1, 12, 123).";
      });
      return;
    }

    setState(() {
      errorMessage = null;
      isLoading = true;
    });

    try {
      int numeroTicket = int.parse(numeroTicketStr);
      final resultat = await _ticketService.verifierTicket(numeroTicket);

      if (mounted) {
        if (resultat['existe']) {
          // Ticket valide, navigation vers HomePage avec les données du ticket
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => HomePage(ticketData: resultat['ticket']),
            ),
          );
        } else {
          // Ticket invalide
          setState(() {
            errorMessage = resultat['message'];
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = "Erreur lors de la vérification: $e";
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
      body: Stack(
        children: [
          // Fond en dégradé
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF007CF0), Color(0xFF00DFD8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          
          // Contenu central
          Center(
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icône et titre
                  Icon(
                    Icons.confirmation_number,
                    size: 60,
                    color: Colors.blue[700],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Vérification du ticket",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[800],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Saisissez votre numéro de ticket",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Champ de saisie
                  TextField(
                    controller: ticketController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[800],
                    ),
                    decoration: InputDecoration(
                      hintText: "123",
                      hintStyle: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 24,
                      ),
                      contentPadding: EdgeInsets.all(20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: Colors.blue[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: Colors.blue[600]!, width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.blue[50],
                    ),
                    maxLength: 3,
                  ),
                  const SizedBox(height: 20),

                  // Message d'erreur
                  if (errorMessage != null) ...[
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              errorMessage!,
                              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Bouton de vérification
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _verifierTicket,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.blue[700],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isLoading
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text(
                                  "Vérification...",
                                  style: TextStyle(fontSize: 18, color: Colors.white),
                                ),
                              ],
                            )
                          : Text(
                              "Vérifier le ticket",
                              style: TextStyle(fontSize: 18, color: Colors.white),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
} 