import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../providers/peliculas_provider.dart';
import 'detalle_screen.dart';
import 'form_pelicula_screen.dart';
import 'portada_pelicula.dart';

class ListadoScreen extends ConsumerWidget {
  const ListadoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(authStateProvider).valueOrNull;
    final peliculas = ref.watch(peliculasProvider);
    final nombre = usuario?.displayName;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Películas'),
            if (nombre != null && nombre.isNotEmpty)
              Text('Hola, $nombre',
                  style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).cerrarSesion(),
          ),
        ],
      ),
      body: peliculas.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('No se pudieron cargar las películas:\n$e',
                textAlign: TextAlign.center),
          ),
        ),
        data: (lista) {
          if (lista.isEmpty) {
            return const Center(
              child: Text('Todavía no hay películas.\nAgregá la primera con el botón +',
                  textAlign: TextAlign.center),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: lista.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final p = lista[i];
              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                leading: PortadaPelicula(url: p.portadaUrl, width: 48, height: 72),
                title: Text(p.titulo,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${p.director} · ${p.anio}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => DetalleScreen(peliculaId: p.id))),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
        onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const FormPeliculaScreen())),
      ),
    );
  }
}
