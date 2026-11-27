import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/pelicula.dart';
import '../providers/peliculas_provider.dart';
import 'form_pelicula_screen.dart';
import 'portada_pelicula.dart';

class DetalleScreen extends ConsumerWidget {
  final String peliculaId;
  const DetalleScreen({super.key, required this.peliculaId});

  Future<void> _eliminar(BuildContext context, WidgetRef ref, Pelicula p) async {
    // Se toman antes de los await para no usar el context después
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar película'),
        content: Text('¿Seguro que querés eliminar "${p.titulo}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmar != true) return;

    final ok =
        await ref.read(peliculasControllerProvider.notifier).eliminar(p.id);
    if (ok) {
      navigator.pop();
      messenger
          .showSnackBar(SnackBar(content: Text('"${p.titulo}" eliminada')));
    } else {
      messenger.showSnackBar(
          const SnackBar(content: Text('No se pudo eliminar la película')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Escucha el documento en tiempo real: si se edita, el detalle se actualiza solo
    final pelicula = ref.watch(peliculaProvider(peliculaId));
    final ocupado = ref.watch(peliculasControllerProvider).isLoading;

    return pelicula.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) =>
          Scaffold(appBar: AppBar(), body: Center(child: Text('Error: $e'))),
      data: (p) {
        if (p == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Esta película ya no existe')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(p.titulo),
            actions: [
              IconButton(
                tooltip: 'Editar',
                icon: const Icon(Icons.edit),
                onPressed: ocupado
                    ? null
                    : () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => FormPeliculaScreen(pelicula: p))),
              ),
              IconButton(
                tooltip: 'Eliminar',
                icon: const Icon(Icons.delete),
                onPressed: ocupado ? null : () => _eliminar(context, ref, p),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Las portadas de películas son verticales (2:3): se muestran enteras
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 240),
                  child: AspectRatio(
                    aspectRatio: 2 / 3,
                    child: PortadaPelicula(
                      url: p.portadaUrl,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(p.titulo, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              _Dato(icono: Icons.person, etiqueta: 'Director', valor: p.director),
              _Dato(
                  icono: Icons.calendar_today,
                  etiqueta: 'Año',
                  valor: '${p.anio}'),
              _Dato(icono: Icons.tag, etiqueta: 'ID', valor: p.id),
              const SizedBox(height: 16),
              Text('Descripción',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(p.descripcion),
            ],
          ),
        );
      },
    );
  }
}

class _Dato extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String valor;
  const _Dato(
      {required this.icono, required this.etiqueta, required this.valor});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icono),
      title: Text(etiqueta),
      subtitle: Text(valor),
    );
  }
}
