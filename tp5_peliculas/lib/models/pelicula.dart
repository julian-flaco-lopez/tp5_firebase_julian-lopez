import 'package:cloud_firestore/cloud_firestore.dart';

/// Una película guardada en la colección `peliculas` de Firestore.
class Pelicula {
  final String id; // ID del documento de Firestore
  final String titulo;
  final String descripcion;
  final String portadaUrl;
  // Datos adicionales de la temática
  final String director;
  final int anio;

  const Pelicula({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.portadaUrl,
    required this.director,
    required this.anio,
  });

  factory Pelicula.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Pelicula(
      id: doc.id,
      titulo: d['titulo'] as String? ?? '',
      descripcion: d['descripcion'] as String? ?? '',
      portadaUrl: d['portadaUrl'] as String? ?? '',
      director: d['director'] as String? ?? '',
      anio: (d['anio'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'titulo': titulo,
        'descripcion': descripcion,
        'portadaUrl': portadaUrl,
        'director': director,
        'anio': anio,
      };
}
