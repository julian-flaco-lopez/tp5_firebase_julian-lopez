import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/pelicula.dart';
import '../providers/peliculas_provider.dart';
import 'portada_pelicula.dart';
import 'validadores.dart';

/// Formulario de alta (pelicula == null) o de modificación (pelicula != null).
class FormPeliculaScreen extends ConsumerStatefulWidget {
  final Pelicula? pelicula;
  const FormPeliculaScreen({super.key, this.pelicula});

  @override
  ConsumerState<FormPeliculaScreen> createState() => _FormPeliculaScreenState();
}

class _FormPeliculaScreenState extends ConsumerState<FormPeliculaScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titulo;
  late final TextEditingController _director;
  late final TextEditingController _anio;
  late final TextEditingController _portadaUrl;
  late final TextEditingController _descripcion;

  bool get _esEdicion => widget.pelicula != null;

  @override
  void initState() {
    super.initState();
    final p = widget.pelicula;
    // En edición, el formulario arranca con los datos actuales
    _titulo = TextEditingController(text: p?.titulo ?? '');
    _director = TextEditingController(text: p?.director ?? '');
    _anio = TextEditingController(text: p != null ? '${p.anio}' : '');
    _portadaUrl = TextEditingController(text: p?.portadaUrl ?? '');
    _descripcion = TextEditingController(text: p?.descripcion ?? '');
  }

  @override
  void dispose() {
    for (final c in [_titulo, _director, _anio, _portadaUrl, _descripcion]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final pelicula = Pelicula(
      id: widget.pelicula?.id ?? '',
      titulo: _titulo.text.trim(),
      director: _director.text.trim(),
      anio: int.parse(_anio.text.trim()),
      portadaUrl: _portadaUrl.text.trim(),
      descripcion: _descripcion.text.trim(),
    );

    final controller = ref.read(peliculasControllerProvider.notifier);
    final ok = _esEdicion
        ? await controller.editar(pelicula)
        : await controller.agregar(pelicula);

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (ok) {
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(
          content: Text(_esEdicion ? 'Cambios guardados' : 'Película agregada')));
    } else {
      messenger.showSnackBar(
          const SnackBar(content: Text('No se pudo guardar. Probá de nuevo.')));
    }
  }

  InputDecoration _deco(String label, {String? hint}) => InputDecoration(
      labelText: label, hintText: hint, border: const OutlineInputBorder());

  @override
  Widget build(BuildContext context) {
    final guardando = ref.watch(peliculasControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(_esEdicion ? 'Editar película' : 'Nueva película')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Vista previa de la portada a partir de la URL
            ValueListenableBuilder(
              valueListenable: _portadaUrl,
              builder: (_, value, __) => Center(
                child: PortadaPelicula(
                  url: value.text.trim(),
                  width: 120,
                  height: 180,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titulo,
              decoration: _deco('Título'),
              validator: (v) => validarRequerido(v, 'el título'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _director,
              decoration: _deco('Director', hint: 'Ej: Christopher Nolan'),
              validator: (v) => validarRequerido(v, 'el director'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _anio,
              keyboardType: TextInputType.number,
              decoration: _deco('Año'),
              validator: validarAnio,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _portadaUrl,
              keyboardType: TextInputType.url,
              decoration: _deco('URL de la portada', hint: 'https://...'),
              validator: validarUrl,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descripcion,
              maxLines: 4,
              decoration: _deco('Descripción'),
              validator: (v) => validarRequerido(v, 'la descripción'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: guardando ? null : _guardar,
              icon: guardando
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
              label: Text(_esEdicion ? 'Guardar cambios' : 'Agregar película'),
            ),
          ],
        ),
      ),
    );
  }
}
