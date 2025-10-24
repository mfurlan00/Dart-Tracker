# Dart Tracker

Aplicacion Flutter para registrar partidas de dardos y analizar el progreso de los jugadores sin conexion. Todo se persiste en Hive de forma local y se utiliza Riverpod para la gestion de estado.

## Requisitos

- Flutter 3.x con soporte para Material 3.
- Dart SDK 3.3 o superior.

## Configuracion inicial

```bash
flutter pub get
flutter run
```

## Comandos utiles

```bash
flutter pub get
flutter run
flutter build appbundle --release
```

## Estructura principal

- `lib/main.dart`: inicializacion de Hive, registro de adaptadores y datos de ejemplo.
- `lib/app.dart`: configuracion de MaterialApp con tema claro/oscuro y Router.
- `lib/core/`: utilidades, temas, adaptadores Hive y textos centralizados.
- `lib/data/`: modelos con null-safety y repositorios para jugadores y partidas.
- `lib/features/`: pantallas organizadas por modulo (home, players, new_match, scoring, analytics, settings).
- `lib/routing/app_router.dart`: rutas nombradas para toda la navegacion.
- `test/`: pruebas basicas para modelos, estadisticas y repositorios.

## Caracteristicas destacadas

- Registro y edicion de jugadores, con buscador y detalles por jugador.
- Asistente para crear partidas 301/501 con seleccion de jugadores, numero de legs y quien inicia.
- Pantalla de puntuacion en vivo con teclado numerico personalizado, undo, bust y control de cierre con doble.
- Estadisticas completas calculadas localmente (promedios, checkout, consistencia, etc.) y graficas con fl_chart.
- Exportacion JSON/CSV e importacion con copia de seguridad previa.
- Ajustes para tema, requerir doble al cerrar y reseteo de datos.
- Seed inicial con jugadores y partida de ejemplo para probar de inmediato.

## Localizacion

El proyecto usa cadenas en espanol centralizadas en `lib/core/strings.dart`. Mas adelante se puede migrar a ARB/localizations oficiales si hace falta.

## Pruebas

```bash
flutter test
```

Incluyen pruebas de modelos (serializacion), estadisticas y repositorios (con Hive en disco temporal).

## Notas

- El proyecto esta optimizado para VS Code, pero puede abrirse en cualquier IDE compatible con Flutter.
- No se requiere conexion a internet en tiempo de ejecucion salvo para exportar/importar manualmente los ficheros generados.
