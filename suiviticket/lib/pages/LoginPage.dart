import 'package:flutter/material.dart';
import 'package:suiviticket/pages/HomePage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String? errorMessage; // Pour stocker le message d'erreur
  bool isLoading = false;

  Future<void> _handleLogin() async {
    String email = usernameController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = "Veuillez renseigner tous les champs.";
      });
      return;
    }

    setState(() {
      errorMessage = null;
      isLoading = true;
    });

    try {
      print('Tentative de connexion avec: $email');
      
      // Authentification Firebase
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('Authentification Firebase réussie pour: ${userCredential.user?.email}');

      // Vérification dans Firestore (base de app_ticket)
      var userDoc = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email)
          .where('role', isEqualTo: 'user')
          .get();

      print('Documents trouvés dans Firestore: ${userDoc.docs.length}');

      if (userDoc.docs.isNotEmpty) {
        // L'utilisateur existe dans la base de app_ticket
        print('Utilisateur autorisé, redirection vers HomePage');
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => HomePage()),
          );
        }
      } else {
        // L'utilisateur n'existe pas dans la base de app_ticket
        print('Utilisateur non trouvé dans Firestore, déconnexion');
        await FirebaseAuth.instance.signOut();
        setState(() {
          errorMessage = "Accès refusé : utilisateur non autorisé dans la base de données.";
        });
      }
    } on FirebaseAuthException catch (e) {
      print('Erreur Firebase Auth: ${e.code} - ${e.message}');
      setState(() {
        if (e.code == 'user-not-found') {
          errorMessage = "Aucun utilisateur trouvé avec cet email.";
        } else if (e.code == 'wrong-password') {
          errorMessage = "Mot de passe incorrect.";
        } else if (e.code == 'invalid-email') {
          errorMessage = "Format d'email invalide.";
        } else if (e.code == 'user-disabled') {
          errorMessage = "Ce compte utilisateur a été désactivé.";
        } else {
          errorMessage = "Erreur d'authentification : ${e.message}";
        }
      });
    } catch (e) {
      print('Erreur générale: $e');
      setState(() {
        errorMessage = "Erreur de connexion : ${e.toString()}";
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0), // margin autour
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Connexion",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
              SizedBox(height: 30),

              // Champ nom d'utilisateur
              TextField(
                controller: usernameController,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.all(20),
                  labelText: "Email",
                  hintText: "Entrez votre email",
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 20),

              // Champ mot de passe
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.all(20),
                  labelText: "Mot de passe",
                  hintText: "Entrez votre mot de passe",
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              SizedBox(height: 20),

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
                SizedBox(height: 10),
              ],

              // Bouton Se connecter
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.blue[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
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
                              "Connexion...",
                              style: TextStyle(fontSize: 18, color: Colors.white),
                            ),
                          ],
                        )
                      : Text(
                          "Se connecter",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
