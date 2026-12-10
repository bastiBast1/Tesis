# Diálogos bilingües y grabaciones de Mila

Los 12 diálogos de `MJ01-M01` se cargan desde el [catálogo JSON empaquetado](../../assets/mila/minijuegos/mj01/dialogos_mj01_es_provisional.json). La [misión jugable](../misiones/README.md) mantiene el español provisional. Al pedir una pista para la canoa o la flor, reutiliza el texto de reintento y muestra un halo sobre el objeto.

## Agregar y validar contenido

1. Agrega una entrada al JSON de la misión. Asigna un `id` estable y único, `speaker_id`, `text_es` y `role`. El cargador asigna el estado visual a partir del rol y obtiene el ID de misión del encabezado.
2. Completa `text_awajun` con el texto revisado y cambia `validation_status` a `validado` después de la revisión del contenido. El panel da prioridad al awajún validado y puede mostrar el español como apoyo mediante `showSpanishSupport`. Mientras falte texto validado, muestra el español.
3. Guarda una grabación aprobada en `assets/mila/audio/`. La carpeta directa ya está registrada en `pubspec.yaml`.
4. En la entrada con el ID correspondiente, configura `audio_awajun_asset` con la ruta completa relativa al proyecto, como `assets/mila/audio/mj01-m01-bienvenida.wav`. El control aparece cuando el texto está validado y la grabación está empaquetada.
5. Carga el catálogo con `DialogueCatalog.loadForest(bundle)` y busca la entrada por ID con `find`. La misión entrega esa intervención a `MilaDialoguePanel`. `onContinue` y `onHelp` son opcionales.

## Voz y animación

El audio se inicia con «Escuchar en awajún». El estado de reproducción del backend activa `talking` y el clip visual de habla. El panel vuelve a `idle` al terminar, detenerse o fallar. Al abandonar la pantalla se libera el reproductor. El saludo y la celebración se pueden seleccionar mediante `animationState` para sus propios eventos. La animación respeta la preferencia de movimiento reducido.

## Verificación con futuras grabaciones

Las pruebas automatizadas usan un reproductor simulado para ejercitar el inicio, fin, repetición, detención, fallo y liberación. Con las grabaciones aprobadas, faltará comprobar en Windows y Android el sonido físico, la correspondencia entre texto y audio, y la reproducción desde una instalación sin conexión.

En este incremento, `flutter analyze --no-pub` terminó sin incidencias, pasaron 11 pruebas y `flutter build windows --no-pub` generó el ejecutable Release. El ajuste de CMake para WinRT se aplica únicamente al plugin de audio cuando el SDK de Windows es anterior a 10.0.22000.

El plugin de reproducción declara soporte para Windows y Android. La persistencia de **perfiles** tiene una limitación independiente. `openDatabase` sigue abriendo SQLite solo en Windows, por lo que el recorrido completo desde Perfiles queda pendiente en Android. [Plataformas del reproductor](https://pub.dev/packages/audioplayers).
