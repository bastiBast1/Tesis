# Misión 01 · Explorando nuestro entorno

La tarjeta **El bosque habla** del módulo **Aprender awajún** abre la misión. El identificador del minijuego es `MJ01`, el de la misión es `MJ01-M01` y la versión de contenido es `1`.

## Recorrido

1. Mila saluda. «¡Vamos!» abre el primer desafío.
2. El estudiante selecciona el árbol. Un error permite volver a intentar. «Pista» y el segundo error muestran la pista correspondiente.
3. El estudiante selecciona la canoa en la ribera.
4. El estudiante encuentra y toca la única flor roja de la ilustración.
5. «Continuar» tras el tercer acierto muestra la despedida, la celebración y el resumen. Desde allí se puede volver al mapa o practicar de nuevo.

La escena usa `mj01_m01_bosque.png` completa con `BoxFit.contain`. Los polígonos de `zonas_interactivas_mj01.json` se calculan respecto al rectángulo real de la imagen. La zona del árbol tiene dos polígonos. «Pista» y el segundo error marcan temporalmente el objetivo. Un acierto muestra un resplandor y actualiza el contador. El diálogo está debajo de la escena.

## Fondos reemplazables de MJ01

Los fondos y las zonas táctiles están en `assets/mila/minijuegos/mj01/`.

| Escena | Fondo | Zonas táctiles |
|---|---|---|
| Bosque | `mj01_m01_bosque.png` | `zonas_interactivas_mj01.json` |
| Orilla del río | `mj01_m02_orilla_del_rio.png` | `zonas_m02.json` |
| Patio de la casa | `mj01_m03_patio_de_la_casa.png` | `zonas_m03.json` |
| Chacra | `mj01_m04_chacra.png` | `zonas_m04.json` |

Entrega cada fondo como PNG de 1672 × 941 px con el mismo nombre y sin texto ni interfaz. Si un objeto cambia de posición o tamaño, vuelve a delimitar su zona en el JSON correspondiente.

Para inspeccionar los contornos en Windows, ejecuta `flutter run -d windows --dart-define=MILA_MJ01_HOTSPOTS=true`.

[Captura del tercer desafío renderizado por Flutter](mj01-escena-en-ejecucion.png).

## Código y contenido

- [Definición de la misión](../../lib/features/games/forest/forest_mission.dart) declara los objetivos, el orden y los IDs de diálogo. Para otra misión del bosque, crea un `ForestMission` con ID, versión, título y desafíos propios, registra sus diálogos antes de enlazarla y pásala a `ForestMissionScreen`.
- [Estado de la sesión](../../lib/features/games/forest/forest_run.dart) aplica las condiciones de acierto, lleva el total de intentos y habilita el avance. Cambiar una traducción o grabación solo requiere editar el catálogo.
- [Guía bilingüe y audio](../dialogos/README.md) explica cómo añadir traducciones validadas y registrar grabaciones locales en `assets/mila/audio/`. Los diálogos de esta misión están pendientes de validación y se muestran en español. Las instrucciones pueden activar un gesto visual de explicación. Las animaciones de voz dependen del reproductor.

## Progreso offline

SQLite v2 añade `mission_progress` mediante una migración. La clave combina perfil, misión y versión de contenido. Se registra un punto de control al empezar y con cada intento. El número de desafíos superados determina cuál se reanuda al abrir la misión de nuevo. La fecha de finalización se guarda junto con el tercer acierto. Las nuevas partidas de práctica mantienen el registro de finalización y sus intentos originales.

La actualización visual conserva el identificador y la versión. Si el registro tenía dos desafíos superados, ahora se reanuda buscando la flor. Las misiones ya completadas siguen completadas. La apertura de SQLite en Android y la reproducción física con grabaciones awajún validadas quedan pendientes de verificación.
