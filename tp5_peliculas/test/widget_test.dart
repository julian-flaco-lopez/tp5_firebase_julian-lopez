// Pruebas de las validaciones de los formularios.
// Reemplaza el test de ejemplo que genera `flutter create`.
import 'package:flutter_test/flutter_test.dart';
import 'package:tp5_peliculas/screens/validadores.dart';

void main() {
  test('campos obligatorios', () {
    expect(validarRequerido('', 'el título'), isNotNull);
    expect(validarRequerido('   ', 'el título'), isNotNull);
    expect(validarRequerido('Matrix', 'el título'), isNull);
  });

  test('formato de email', () {
    expect(validarEmail('messi'), isNotNull);
    expect(validarEmail('messi@'), isNotNull);
    expect(validarEmail('messi@gmail.com'), isNull);
  });

  test('URL de la portada', () {
    expect(validarUrl('portada.jpg'), isNotNull);
    expect(validarUrl('https://image.tmdb.org/t/p/w500/portada.jpg'), isNull);
  });

  test('año', () {
    expect(validarAnio('abc'), isNotNull);
    expect(validarAnio('1800'), isNotNull);
    expect(validarAnio('1999'), isNull);
  });
}
