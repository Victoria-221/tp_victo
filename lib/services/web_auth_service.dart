import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class WebAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: '955655351939-9rlcs8nm5jpn93jpta53gv4c4imfksn1.apps.googleusercontent.com',
  );

  /// Méthode optimisée pour l'authentification Google sur le web
  Future<UserCredential?> signInWithGoogleWeb() async {
    if (!kIsWeb) {
      throw UnsupportedError('Cette méthode est uniquement pour le web');
    }

    try {
      // Essayer d'abord la connexion silencieuse
      final GoogleSignInAccount? googleUser = await _googleSignIn.signInSilently();
      
      if (googleUser != null) {
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        return await _auth.signInWithCredential(credential);
      }

      // Si la connexion silencieuse échoue, utiliser renderButton serait idéal
      // mais pour la compatibilité, on utilise signIn avec gestion d'erreur
      final GoogleSignInAccount? signInUser = await _googleSignIn.signIn();
      if (signInUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await signInUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      
      return await _auth.signInWithCredential(credential);
    } catch (e) {
      print('Erreur d\'authentification Google Web: $e');
      return null;
    }
  }

  /// Déconnexion
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await _auth.signOut();
  }
}