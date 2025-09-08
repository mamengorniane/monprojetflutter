import 'package:flutter/material.dart';

class TicketCard extends StatelessWidget {
  final String title;
  final String status;
  final String? subtitle;
  final VoidCallback? onTap;

  const TicketCard({Key? key, required this.title, required this.status, this.subtitle, this.onTap}) : super(key: key);

  Color getStatusColor() {
    switch (status) {
      case 'en_cours':
        return Colors.orange;
      case 'termine':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  String getStatusLabel() {
    switch (status) {
      case 'en_cours':
        return 'En cours';
      case 'termine':
        return 'Terminé';
      default:
        return 'En attente';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (subtitle != null) Text(subtitle!),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: getStatusColor().withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            getStatusLabel(),
            style: TextStyle(
              color: getStatusColor(),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
