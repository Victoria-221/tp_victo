import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId:
        '955655351939-9rlcs8nm5jpn93jpta53gv4c4imfksn1.apps.googleusercontent.com',
  );

  /// Stream d'auth (écoute les changements d'utilisateur)
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Connexion Google + Firebase
  Future<UserCredential?> signInWithGoogle() async {
    if (kIsWeb) {
      // Pour le web, utiliser directement Firebase Auth avec GoogleAuthProvider
      // Cela évite le problème de l'API People qui n'est pas nécessaire
      try {
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        // Ajouter des scopes si nécessaire
        googleProvider.addScope('email');
        googleProvider.addScope('profile');
        
        // Utiliser signInWithPopup pour le web
        return await _auth.signInWithPopup(googleProvider);
      } catch (e) {
        print('Google sign-in failed: $e');
        // Si popup échoue (bloqué par le navigateur), essayer redirect
        try {
          final GoogleAuthProvider googleProvider = GoogleAuthProvider();
          googleProvider.addScope('email');
          googleProvider.addScope('profile');
          return await _auth.signInWithRedirect(googleProvider);
        } catch (e2) {
          print('Google sign-in redirect also failed: $e2');
          return null;
        }
      }
    } else {
      // Pour mobile/desktop, utiliser google_sign_in
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      return await _auth.signInWithCredential(credential);
    }
  }

  /// Connexion Twitter + Firebase
  Future<UserCredential?> signInWithTwitter() async {
    if (kIsWeb) {
      // Twitter Sign-In n'est pas supporté sur le web avec Firebase Auth
      // Firebase Auth ne supporte pas Twitter/X sur le web, seulement sur mobile
      print('Twitter Sign-In n\'est pas supporté sur le web avec Firebase Auth');
      throw UnsupportedError(
        'Twitter/X Sign-In n\'est pas disponible sur le web. '
        'Firebase Auth ne supporte Twitter/X que sur les plateformes mobiles (Android/iOS).'
      );
    }
    
    try {
      final TwitterAuthProvider twitterProvider = TwitterAuthProvider();
      final UserCredential userCredential =
          await _auth.signInWithProvider(twitterProvider);
      return userCredential;
    } catch (e) {
      print('Erreur Twitter Sign-In: $e');
      return null;
    }
  }

  /// Sign out (Google + Firebase)
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await _auth.signOut();
  }
}
