import 'package:flutter/material.dart';
import 'package:suiviticket/pages/TicketVerificationPage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/notification_monitor_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Démarrer la surveillance des notifications
  final monitorService = NotificationMonitorService();
  
  // Nettoyer les anciennes notifications au démarrage
  await monitorService.cleanupOldNotifications();
  
  monitorService.startMonitoring();
  
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion de Tickets',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: TicketVerificationPage(),
    );
  }
}
