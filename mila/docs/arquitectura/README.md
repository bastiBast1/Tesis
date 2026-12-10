# Arquitectura de Mila

Mila es un prototipo educativo intercultural para estudiantes de primero y segundo grado. Usa Flutter y Dart para la interfaz, `material_ui` para los componentes visuales, Drift con SQLite para los perfiles y `path` para componer la ruta local de la base de datos. Windows es la plataforma con persistencia habilitada.

| Ruta | Responsabilidad |
| --- | --- |
| `lib/main.dart` | Inicializa Flutter, construye la base local e inicia la aplicación. |
| `lib/app/` | Configuración de `MaterialApp`, tema y transición compartida de `MilaRoute`. |
| `lib/core/widgets/` | Escenario, paneles, tarjetas, botones y otros widgets ilustrados compartidos. |
| `lib/features/onboarding/` | Introducción amazónica y bienvenida. |
| `lib/features/profiles/` | Formulario, lista y selección de perfiles. |
| `lib/features/student/` | Mapa, catálogo de los dos módulos y Cuaderno de Aventuras. |
| `lib/features/games/` | Catálogo de diálogos, pantalla introductoria compartida, audio local y primera misión jugable de El bosque habla. |
| `lib/features/animations/` | Animación del personaje, reloj de escena, ambiente y reacciones de la interfaz. |
| `lib/data/local/` | Apertura de SQLite, tablas, restricciones y operaciones de Drift. |
| `assets/mila/` y `design/` | Recursos empaquetados y referencias de diseño, respectivamente. |
| `test/` | Pruebas de widgets y persistencia local. |

```mermaid
flowchart TD
    Main["main.dart"] --> App["MilaApp y MilaRoute"]
    Main --> Data["AppDatabase / Drift"]
    App --> Welcome["Intro y bienvenida"]
    Welcome --> Profiles["Perfiles"]
    Profiles --> Student["Mapa de Aventuras"]
    Student --> Modules["Aprender awajún · Enseñar en awajún"]
    Modules --> Game["Cinco introducciones y misión El bosque habla"]
    Game --> Data
    Student --> Notebook["Cuaderno de Aventuras"]
    Profiles --> Data
    Data --> SQLite["SQLite local"]
    Welcome --> Widgets["Widgets ilustrados"]
    Student --> Widgets
    Widgets --> Motion["Animaciones"]
    Motion --> Assets["Manifiesto y PNG empaquetados"]
```

## Navegación y datos

La bienvenida abre Perfiles. Al seleccionar un perfil, la pantalla guarda su identificador y abre el Mapa de Aventuras. El mapa permite entrar a cualquiera de los dos módulos o al Cuaderno de Aventuras. Cada módulo muestra tres tarjetas. El bosque habla abre la primera misión jugable y las otras cinco abren su introducción. El cuaderno muestra un estado vacío de progreso.

`Navigator` mantiene la pila de pantallas y `MilaRoute` aplica la transición que comparten. Las pantallas conservan sus destinos en el lugar donde se inicia la interacción.

Drift abre `%LOCALAPPDATA%/Mila/mila.sqlite` de forma diferida en Windows. `profiles` guarda nombres e identificadores y `active_profiles` conserva la última selección. El esquema 2 añade `mission_progress`. La pantalla de perfiles observa la lista local y guarda la selección antes de navegar. Los nombres se recortan y validan en la base local además de la validación del formulario. [Persistencia de la misión](../misiones/README.md).

## Animaciones y recursos

La intro tiene fases temporizadas durante cinco segundos y se puede omitir. Con movimiento reducido, muestra la bienvenida inmediatamente. `MilaCharacter` precarga los fotogramas PNG que enumera el manifiesto y dispone de un retrato de reserva. La intro usa el saludo de medio cuerpo, el mapa usa el saludo de cuerpo completo y los módulos usan el gesto de explicación. El clip de celebración está disponible en el componente para un uso futuro.

El reloj de escena controla la reproducción en la ruta visible con la aplicación activa y las animaciones habilitadas. El fondo, los iconos y el banner son recursos empaquetados. Las pantallas crean sus controles y textos como widgets Flutter. [Brief V3](../../design/BRIEF_UNICO_MILA_V3.md) · [Contrato de animaciones V3](../../design/ANIMACIONES_MILA_V3.md).

## Movimientos de la refactorización

| Ruta anterior dentro de `lib/` | Ruta nueva o destino de la extracción |
| --- | --- |
| `main.dart` | `app/mila_app.dart` recibe `MilaApp`. `main.dart` conserva el arranque. |
| `features/welcome/welcome_screen.dart` | `features/onboarding/welcome_screen.dart` |
| `features/adventures/adventure_motion.dart` | `features/animations/adventure_motion.dart` y `app/mila_route.dart` |
| `features/adventures/mila_character.dart` | `features/animations/mila_character.dart` |
| `features/adventures/adventure_widgets.dart` | `core/widgets/adventure_widgets.dart` |
| `features/adventures/adventure_screens.dart` | `features/student/adventure_screens.dart` y `features/games/game_introduction_screen.dart` |
| `features/adventures/adventure_catalog.dart` | `features/student/adventure_catalog.dart` y `features/games/adventure_game.dart` |
