import 'package:flutter/material.dart';

/// Muestra la portada desde la URL guardada en Firestore, con un ícono
/// de reemplazo si la URL está vacía o no carga.
class PortadaPelicula extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  const PortadaPelicula({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: Colors.grey.shade300,
      child: const Icon(Icons.movie, color: Colors.grey),
    );

    return ClipRRect(
      borderRadius: borderRadius,
      child: url.isEmpty
          ? placeholder
          : Image.network(
              url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
              loadingBuilder: (context, child, progreso) => progreso == null
                  ? child
                  : SizedBox(
                      width: width,
                      height: height,
                      child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2))),
            ),
    );
  }
}
