String? validarRequerido(String? valor, String campo) {
  if (valor == null || valor.trim().isEmpty) return 'Completá $campo';
  return null;
}

/// Formato válido: algo@dominio.ext, sin espacios.
String? validarEmail(String? valor) {
  final requerido = validarRequerido(valor, 'el email');
  if (requerido != null) return requerido;
  final email = valor!.trim();
  final partes = email.split('@');
  final valido = !email.contains(' ') &&
      partes.length == 2 &&
      partes[0].isNotEmpty &&
      partes[1].contains('.') &&
      !partes[1].startsWith('.') &&
      !partes[1].endsWith('.');
  return valido ? null : 'El email no es válido';
}

String? validarUrl(String? valor) {
  final requerido = validarRequerido(valor, 'la URL de la portada');
  if (requerido != null) return requerido;
  final uri = Uri.tryParse(valor!.trim());
  if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) {
    return 'Poné una URL que empiece con http:// o https://';
  }
  return null;
}

String? validarAnio(String? valor) {
  final requerido = validarRequerido(valor, 'el año');
  if (requerido != null) return requerido;
  final anio = int.tryParse(valor!.trim());
  final actual = DateTime.now().year;
  // 1888: año de la primera película conocida
  if (anio == null || anio < 1888 || anio > actual + 5) {
    return 'Poné un año entre 1888 y ${actual + 5}';
  }
  return null;
}
