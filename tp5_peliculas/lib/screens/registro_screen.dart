import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import 'validadores.dart';

class RegistroScreen extends ConsumerStatefulWidget {
  const RegistroScreen({super.key});

  @override
  ConsumerState<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends ConsumerState<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _apellido = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmacion = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    _email.dispose();
    _password.dispose();
    _confirmacion.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    // El nombre completo queda asociado al perfil del usuario (displayName)
    final nombreCompleto = '${_nombre.text.trim()} ${_apellido.text.trim()}';
    final error = await ref
        .read(authControllerProvider.notifier)
        .registrar(nombreCompleto, _email.text, _password.text);
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
    } else {
      // Queda logueado: volvemos y AuthGate ya muestra el listado
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cargando = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nombre,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                    labelText: 'Nombre', border: OutlineInputBorder()),
                validator: (v) => validarRequerido(v, 'el nombre'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _apellido,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                    labelText: 'Apellido', border: OutlineInputBorder()),
                validator: (v) => validarRequerido(v, 'el apellido'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                    labelText: 'Email', border: OutlineInputBorder()),
                validator: validarEmail,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Contraseña', border: OutlineInputBorder()),
                validator: (v) => validarRequerido(v, 'la contraseña'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirmacion,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Confirmar contraseña',
                    border: OutlineInputBorder()),
                validator: (v) {
                  final req = validarRequerido(v, 'la confirmación');
                  if (req != null) return req;
                  if (v != _password.text) return 'Las contraseñas no coinciden';
                  return null;
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: cargando ? null : _registrar,
                child: cargando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Registrarme'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
