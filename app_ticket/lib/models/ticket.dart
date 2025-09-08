import 'package:cloud_firestore/cloud_firestore.dart';

class Ticket {
  final String id;
  final int numero;
  final String description;
  final String status;
  final DateTime createdAt;
  final String appName;

  Ticket({
    required this.id,
    required this.numero,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.appName,
  });

  factory Ticket.fromMap(Map<String, dynamic> map, {String? id}) {
    return Ticket(
      id: id ?? (map['id'] ?? ''),
      numero: map['numero'] ?? 0,
      description: map['description'] ?? '',
      status: map['status'] ?? 'attente',
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : (map['createdAt'] is DateTime)
              ? map['createdAt']
              : DateTime.now(),
      appName: map['appName'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'numero': numero,
      'description': description,
      'status': status,
      'createdAt': createdAt,
      'appName': appName,
    };
  }
} 