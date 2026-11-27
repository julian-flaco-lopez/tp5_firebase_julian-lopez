import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

/// Estado de autenticación: emite el usuario actual (o null) cada vez que
/// cambia la sesión o el perfil (por ejemplo, al guardar el nombre).
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).userChanges();
});

/// UID del usuario logueado. Solo notifica cuando cambia el usuario.
final uidProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).valueOrNull?.uid;
});

/// Operaciones de autenticación. El estado indica si hay una operación en curso.
final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);

class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  FirebaseAuth get _auth => ref.read(firebaseAuthProvider);

  /// Devuelve null si salió bien, o un mensaje de error para mostrar.
  Future<String?> iniciarSesion(String email, String password) async {
    state = const AsyncLoading();
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      state = const AsyncData(null);
      return null;
    } on FirebaseAuthException catch (e) {
      state = const AsyncData(null);
      return mensajeErrorAuth(e);
    }
  }

  /// Crea la cuenta y guarda el nombre en el perfil del usuario.
  Future<String?> registrar(String nombre, String email, String password) async {
    state = const AsyncLoading();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(nombre.trim());
      await cred.user?.reload();
      state = const AsyncData(null);
      return null;
    } on FirebaseAuthException catch (e) {
      state = const AsyncData(null);
      return mensajeErrorAuth(e);
    }
  }

  Future<void> cerrarSesion() => _auth.signOut();
}

String mensajeErrorAuth(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-email':
      return 'El email no tiene un formato válido.';
    case 'user-disabled':
      return 'Esta cuenta está deshabilitada.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Email o contraseña incorrectos.';
    case 'email-already-in-use':
      return 'Ya existe una cuenta con ese email.';
    case 'weak-password':
      return 'La contraseña es muy débil (mínimo 6 caracteres).';
    case 'too-many-requests':
      return 'Demasiados intentos. Probá de nuevo en un rato.';
    case 'network-request-failed':
      return 'No hay conexión a internet.';
    case 'operation-not-allowed':
      return 'El login con email y contraseña no está habilitado en Firebase.';
    default:
      return 'Error: ${e.message ?? e.code}';
  }
}
