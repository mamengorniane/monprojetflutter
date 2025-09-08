
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suiviticket/pages/AnnulationPage.dart';
import 'package:suiviticket/pages/EtatPage.dart';
import 'package:suiviticket/pages/NotificationPage.dart';
import 'package:suiviticket/services/notification_service.dart';

class HomePage extends StatelessWidget {
  final Map<String, dynamic>? ticketData;

  const HomePage({Key? key, this.ticketData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF007CF0), Color(0xFF00DFD8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Center(
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Bienvenue 👋",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Gérez votre file d'attente en toute simplicité.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withOpacity(0.7)),
                  ),
                  if (ticketData != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.confirmation_number, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text(
                            "Ticket #${ticketData!['numero']}",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 30),
                  _buildHomeButton(
                    context,
                    icon: Icons.access_time,
                    label: "Consulter ma position",
                    color: Colors.orangeAccent,
                    page: EtatPage(ticketData: ticketData),
                  ),
                  const SizedBox(height: 16),
                  _buildHomeButton(
                    context,
                    icon: Icons.cancel,
                    label: "Annuler la demande",
                    color: Colors.redAccent,
                    page: AnnulationPage(ticketData: ticketData),
                  ),
                  const SizedBox(height: 16),
                  _buildHomeButtonWithBadge(
                    context,
                    icon: Icons.notifications_active,
                    label: "Voir mes notifications",
                    color: Colors.blueAccent,
                    page: NotificationPage(ticketData: ticketData),
                    ticketData: ticketData,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeButton(BuildContext context,
      {required IconData icon,
      required String label,
      required Color color,
      required Widget page}) {
    return ElevatedButton.icon(
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      icon: Icon(icon, size: 24),
      label: Text(label, style: const TextStyle(fontSize: 16)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.8),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 8,
      ),
    );
  }

  Widget _buildHomeButtonWithBadge(BuildContext context,
      {required IconData icon,
      required String label,
      required Color color,
      required Widget page,
      required Map<String, dynamic>? ticketData}) {
    return StreamBuilder<QuerySnapshot>(
      stream: ticketData != null
          ? NotificationService().getNotificationsForTicket(ticketData['numero'])
          : Stream.empty(),
      builder: (context, snapshot) {
        int unreadCount = 0;
        if (snapshot.hasData && snapshot.data != null) {
          unreadCount = snapshot.data!.docs
              .where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return data['read'] == false;
              })
              .length;
        }
        
        return Stack(
          children: [
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
              icon: Icon(icon, size: 24),
              label: Text(label, style: const TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: color.withOpacity(0.8),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 8,
              ),
            ),
            if (unreadCount > 0)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    unreadCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}