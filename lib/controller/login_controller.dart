import 'package:firebase_auth/firebase_auth.dart';
import 'package:l4_seance_2/services/auth_service.dart';

class LoginController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AuthService _authService = AuthService();

  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return 'UTILISATEUR NON TROUVÉ';
      } else if (e.code == 'wrong-password') {
        return 'MAUVAIS MOT DE PASSE';
      } else {
        return "UNE ERREUR S'EST PRODUITE $e";
      }
    }
  }

  Future<String?> register(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == "weak-password") {
        return "MOT DE PASSE COURT";
      } else if (e.code == 'email-already-in-use') {
        return 'EMAIL DÉJÀ UTILISÉ';
      } else {
        return "UNE ERREUR S'EST PRODUITE $e";
      }
    }
  }

  // --- Google Sign-In wrapper ---
  Future<String?> signInWithGoogle() async {
    try {
      final userCredential = await _authService.signInWithGoogle();
      if (userCredential == null) return 'CONNEXION ANNULÉE';
      return null;
    } on FirebaseAuthException catch (e) {
      return "Erreur Firebase: ${e.code}";
    } catch (e) {
      return "Erreur Google Sign-In: $e";
    }
  }

  // --- Twitter Sign-In wrapper ---
  Future<String?> signInWithTwitter() async {
    try {
      final userCredential = await _authService.signInWithTwitter();
      if (userCredential == null) return 'CONNEXION ANNULÉE';
      return null;
    } on UnsupportedError catch (e) {
      return "Twitter Sign-In n'est pas disponible sur cette plateforme";
    } on FirebaseAuthException catch (e) {
      return "Erreur Firebase: ${e.code}";
    } catch (e) {
      return "Erreur Twitter Sign-In: $e";
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }
}
