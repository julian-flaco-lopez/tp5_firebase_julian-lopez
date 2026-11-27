# TP5 Final Firebase — Películas

App Flutter con registro e inicio de sesión (Firebase Authentication, email y contraseña), ABM de películas en Cloud Firestore y manejo de estado con Riverpod.

Cada película tiene: ID (el del documento de Firestore), título, descripción, URL de la portada y, como datos de la temática, director y año.

## Estructura

```
lib/
  main.dart                          inicializa Firebase + ProviderScope
  firebase_options.dart              configuración de Firebase (Android y web)
  models/pelicula.dart               modelo y conversión a/desde Firestore
  providers/auth_provider.dart       estado de sesión (StreamProvider) + login/registro/logout
  providers/peliculas_provider.dart  listado en tiempo real + alta/edición/baja
  screens/auth_gate.dart             muestra login o listado según haya sesión activa
  screens/login_screen.dart          inicio de sesión
  screens/registro_screen.dart       registro (nombre, apellido, email, contraseña y confirmación)
  screens/listado_screen.dart        listado con portada, título y "director · año"
  screens/detalle_screen.dart        detalle con opciones de editar y eliminar
  screens/form_pelicula_screen.dart  alta y modificación
  screens/portada_pelicula.dart      imagen de la portada desde la URL
  screens/validadores.dart           validaciones de los formularios
test/widget_test.dart                tests de las validaciones
firestore.rules                      reglas de seguridad de Firestore
```

## Gestión de estado con Riverpod

- `authStateProvider` (StreamProvider): estado de autenticación y cambios de sesión.
- `peliculasProvider` (StreamProvider): carga y actualización en tiempo real del listado desde Firestore.
- `peliculaProvider` (StreamProvider.family): una película puntual para el detalle.
- `authControllerProvider` y `peliculasControllerProvider` (AsyncNotifier): login/registro/logout y alta, modificación y eliminación.

## Firebase

Proyecto `tp5-peliculas`, ya configurado:
- Authentication con el proveedor Correo electrónico/contraseña.
- Cloud Firestore, colección `peliculas`, con las reglas de `firestore.rules` (solo usuarios logueados leen y escriben).
- Apps registradas: "Peliculas Web" y "Peliculas Android" (`com.example.tp5_peliculas`). Sus datos están en `lib/firebase_options.dart`, así que no hace falta correr `flutterfire configure`.

## Cómo correrlo

1. Descomprimir el zip y, adentro de la carpeta `tp5_peliculas`, generar las carpetas de las plataformas (no pisa `lib/` ni `pubspec.yaml`):
   ```
   flutter create --org com.example --project-name tp5_peliculas .
   ```
   Si se reemplazó `test/widget_test.dart`, volver a copiar el de este zip.
2. En `android/app/build.gradle` (o `build.gradle.kts`) verificar que `minSdk` sea **23** o más.
3. Instalar dependencias, correr los tests y la app:
   ```
   flutter pub get
   flutter test
   flutter run
   ```

## Probado

Compilado y ejecutado en FlutLab (Flutter 3.41, web) contra el proyecto real de Firebase:
- Validaciones de login, registro y alta (campos vacíos, email inválido).
- Registro de los 5 usuarios y login (la sesión se mantiene al reabrir la app).
- Alta de las 10 películas, detalle, edición (se actualiza sola en detalle y listado) y baja.
- Persistencia: después de editar y de eliminar, al recargar la app los cambios se mantienen.
- Cierre de sesión.
- `flutter test`: 4 tests, todos pasan.

## Usuarios de prueba

| Nombre | Email | Contraseña |
|---|---|---|
| Lionel Messi | messi@gmail.com | messi10 |
| Emiliano Martínez | dibu@gmail.com | dibu23 |
| Rodrigo De Paul | depaul@gmail.com | depaul7 |
| Julián Álvarez | julian@gmail.com | julian9 |
| Flaco Lopez | flaco@gmail.com | flaco21 |

## Películas cargadas

| Título | Director | Año |
|---|---|---|
| Inception | Christopher Nolan | 2010 |
| Harry Potter y la cámara de los secretos | Chris Columbus | 2002 |
| Iron Man 2 | Jon Favreau | 2010 |
| Whiplash | Damien Chazelle | 2014 |
| Shutter Island | Martin Scorsese | 2010 |
| Volver al futuro | Robert Zemeckis | 1985 |
| Nace una estrella | Bradley Cooper | 2018 |
| La La Land | Damien Chazelle | 2016 |
| Matrix | Lana Wachowski y Lilly Wachowski | 1999 |
| Spider-Man: Into the Spider-Verse | Bob Persichetti, Peter Ramsey y Rodney Rothman | 2018 |
