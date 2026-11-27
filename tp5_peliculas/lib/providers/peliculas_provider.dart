import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/pelicula.dart';
import 'auth_provider.dart';

final firestoreProvider =
    Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final peliculasRefProvider =
    Provider<CollectionReference<Map<String, dynamic>>>((ref) {
  return ref.watch(firestoreProvider).collection('peliculas');
});

/// Listado en tiempo real: cualquier alta, edición o baja se refleja solo.
final peliculasProvider = StreamProvider<List<Pelicula>>((ref) {
  final uid = ref.watch(uidProvider);
  if (uid == null) return Stream.value(const []); // sin sesión no se consulta
  return ref
      .watch(peliculasRefProvider)
      .orderBy('titulo')
      .snapshots()
      .map((snap) => snap.docs.map(Pelicula.fromDoc).toList());
});

/// Una película puntual (para el detalle). Emite null si se eliminó.
final peliculaProvider =
    StreamProvider.family<Pelicula?, String>((ref, id) {
  return ref
      .watch(peliculasRefProvider)
      .doc(id)
      .snapshots()
      .map((doc) => doc.exists ? Pelicula.fromDoc(doc) : null);
});

/// Alta, modificación y baja. El estado indica si hay una operación en curso
/// o si la última falló.
final peliculasControllerProvider =
    AsyncNotifierProvider<PeliculasController, void>(PeliculasController.new);

class PeliculasController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  CollectionReference<Map<String, dynamic>> get _col =>
      ref.read(peliculasRefProvider);

  Future<bool> agregar(Pelicula p) => _ejecutar(() async {
        await _col.add({
          ...p.toMap(),
          'creadoPor': ref.read(uidProvider),
          'creadoEn': FieldValue.serverTimestamp(),
        });
      });

  Future<bool> editar(Pelicula p) => _ejecutar(() async {
        await _col.doc(p.id).update({
          ...p.toMap(),
          'actualizadoEn': FieldValue.serverTimestamp(),
        });
      });

  Future<bool> eliminar(String id) => _ejecutar(() async {
        await _col.doc(id).delete();
      });

  Future<bool> _ejecutar(Future<void> Function() operacion) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(operacion);
    return !state.hasError;
  }
}
