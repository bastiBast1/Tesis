# Integración de las ocho unidades de Aprender

## Corrección bilingüe

El documento `Mila_Codex_Correccion_Bilingue_Awajun_v2.md` aporta los textos y referentes de esta versión. Hay una lección activa en cada unidad, con 34 actividades de demostración. Las tarjetas bilingües se recorren antes de practicar. Las consignas, intervenciones y respuestas usan las grafías del documento. El botón de ayuda revela el español a pedido. La práctica se guarda por perfil bajo la versión de contenido 3 y conserva los registros de las versiones anteriores.

| Unidad | Actividad disponible | Pendiente |
| --- | --- | --- |
| U01 | Dos turnos con Mila, saludo y ordenación de un intercambio. La presentación usa el nombre del perfil. | Validación comunitaria del diálogo. |
| U02 | Saludo, diálogo de aula, voluntariado, identificación de la escuela en la ilustración y repaso. | Validación comunitaria y desarrollo de las demás lecciones. |
| U03 | Identificación de la canoa, el árbol y la flor. | Intercambio contextual revisado por hablantes. |
| U04 | Identificación de la vivienda, la puerta y el fuego. | Diálogo cotidiano autorizado. |
| U05 | Conteo de dos tazas, tres peces y cuatro flores. | Validación de los numerales y de la pregunta de cantidad. |
| U06 | Selección de etiquetas de acciones visibles. | Preguntas y respuestas conjugadas revisadas por hablantes. |
| U07 | Identificación de la luna, la fogata y la serpiente de la ilustración. | Relato auténtico autorizado y preguntas de comprensión. |
| U08 | Repaso de diálogos, vocabulario y conteo con las escenas ya enseñadas. | Conversación final validada. |

El [catálogo de práctica](../assets/mila/unidades/practica_awajun.json) registra las entradas candidatas con estado `documentado_pendiente_validacion`. El [modelado y la carga](../lib/features/student/units/units_catalog.dart) verifican las referencias de cada paso. La [pantalla de unidades](../lib/features/student/units/units_screen.dart) aplica las fases, el apoyo en español, la interacción visual y el repaso. El [menú](../lib/features/student/adventure_screens.dart) proporciona el nombre del perfil. Las [pruebas](../test/units_test.dart) comprueban el catálogo y los recorridos de U01 y Mi escuela.

Las capturas de la prueba de widgets muestran [la enseñanza bilingüe](pruebas/unidades/mi-escuela-aprender.png), [el diálogo de aula](pruebas/unidades/mi-escuela-practicar.png) y [la selección de la escuela](pruebas/unidades/mi-escuela-escena.png).

`flutter pub get --offline` resolvió las dependencias, `flutter analyze --no-pub` terminó sin hallazgos y las dos pruebas de unidades pasaron. La suite registró 17 pruebas aprobadas y el fallo conocido de MJ01 al esperar el contador `1/3` después del toque en el árbol. Los ocho PNG principales coinciden con los SHA-256 del manifiesto.

## Integración inicial

Desde **Mapa de Aventuras → Aprender awajún → Unidades de Aprender** se puede entrar a las ocho escenas y consultar sus 32 lecciones. U01, U02 y U03 ofrecen 12 lecciones jugables con 34 actividades. U04 a U08 se muestran como vistas previas. U05 incluye una demostración de conteo.

## Contenido por unidad

| Unidad | Disponible | Pendiente |
| --- | --- | --- |
| U01 Nos conocemos | Cuatro lecciones con reconocimiento visual y diálogos sobre el saludo, el estado de ánimo, la presentación y la despedida. Usa la escena principal y los tres complementos del kit. | Revisar las expresiones en awajún con la comunidad. |
| U02 Mi familia y comunidad | Cuatro lecciones sobre la familia, la escuela y la aldea. Mila presenta los roles de parentesco en el guion y los asocia con fichas de los personajes visibles. | Validar las formas de parentesco y su uso local. Las futuras lecciones sobre hermanos o primos necesitan personajes identificados en el guion. |
| U03 Nuestro entorno | Cuatro lecciones con tarjetas del bosque, río, canoa, animales, hojas y flores. Las consignas sitúan por separado los dos usos de *namák* para río y pez. | Confirmar ortografía, equivalencias y pertinencia de las entradas. |
| U04 Mi hogar | Ilustración y títulos de las cuatro lecciones. | Diseñar las actividades y confirmar el vocabulario de hamaca y asiento. |
| U05 Números y cantidades | Demostración «Contemos el entorno» con una canasta, dos tazas, tres peces, tres guacamayos y cuatro flores. Cada grupo se revisó en su recorte. | Completar la secuencia didáctica, comprobar la representación de cinco y validar los numerales. |
| U06 Nuestra vida diaria | Ilustración y títulos de las cuatro lecciones. | Preparar recortes por acción y validar las formas verbales. Comer y despertar siguen pendientes de traducción. |
| U07 Nuestros relatos | Ilustración de ambientación y títulos de las cuatro lecciones. | Obtener un relato autorizado antes de evaluar comprensión. El guion aprobado determinará qué escenas adicionales requiere la secuencia. |
| U08 La gran aventura | Ilustración y títulos de las cuatro lecciones. | Preparar el repaso cuando estén disponibles las actividades de las unidades anteriores. |

## Actividades y estados lingüísticos

Un catálogo JSON aporta las escenas, los títulos y el vocabulario. Un segundo JSON define las consignas, las opciones, las respuestas, los recortes normalizados y las fichas narrativas. La misma pantalla ofrece cuatro mecánicas de práctica. Para objetos y acciones, muestra tarjetas extraídas de los píxeles de la ilustración original. El conteo aísla el grupo correspondiente y usa opciones numéricas. Los diálogos proponen respuestas en español según lo que quiere comunicar un personaje en el guion de esa escena.

Cada lección jugable presenta entre tres y cinco entradas antes de practicar. Las entradas documentadas conservan el aviso de validación comunitaria pendiente. Las frases del prototipo aparecen identificadas y la práctica comprueba el sentido del diálogo en español. El catálogo conserva las entradas con traducción pendiente y las excluye de las respuestas y fichas de aprendizaje. El avance representa práctica de la lección.

Se conservaron las ocho ilustraciones y sus tres complementos, con los mismos bytes que en el kit. La interfaz reutiliza el cartel de madera, los paneles crema y el sprite animado aprobado de Mila. La guía que aparece en algunas ilustraciones sigue en sus píxeles originales y el sprite interactivo se sitúa fuera de la imagen. Si se decide eliminar una duplicación visual, corresponde revisarla en una edición de arte aparte. Las tarjetas mantienen la proporción del recorte y ofrecen objetivos táctiles de al menos 48 dp.

## Progreso y compatibilidad

Las lecciones guardan el número de actividades resueltas por perfil en la tabla de progreso existente, con claves como `APRENDER-U01-L1` y versión de contenido 1. Un acierto guarda el avance antes de habilitar «Continuar». Al volver a entrar se retoma la primera actividad pendiente. Repetir una lección terminada conserva el registro previo. Las demostraciones se ejecutan sin guardar avance.

La integración conserva el esquema SQLite, la ruta de Windows y las claves de MJ01 y MJ02. Android obtiene el directorio privado de la aplicación mediante un canal local y usa el mismo esquema Drift. Los accesos de los minijuegos, el mapa, la bienvenida y el módulo Enseñar siguen disponibles.

## Archivos

| Ruta | Cambio |
| --- | --- |
| [Catálogo y estados](../lib/features/student/units/units_catalog.dart) | Modelos, carga y verificación de referencias curriculares. |
| [Pantallas de unidades](../lib/features/student/units/units_screen.dart) | Catálogo, vistas previas, prácticas y reanudación. |
| [Actividades](../assets/mila/unidades/actividades.json) y [currículo](../assets/mila/unidades/curriculo_visual_8_unidades.json) | Configuración de prácticas y copia íntegra del currículo del kit. |
| [Escenarios](../assets/mila/unidades/escenarios/) y [pubspec.yaml](../pubspec.yaml) | Once PNG originales y registro de recursos Flutter. |
| [Menú del estudiante](../lib/features/student/adventure_screens.dart) | Acceso a las unidades desde Aprender. |
| [Apertura de SQLite](../lib/data/local/open_database.dart) y [MainActivity.kt](../android/app/src/main/kotlin/com/example/mila/MainActivity.kt) | Resolución de la carpeta privada de Android. |
| [Pruebas de unidades](../test/units_test.dart) | Contrato del catálogo, navegación, diseño y persistencia. |

## Verificación

Los comandos se ejecutaron desde `mila/`.

| Comprobación | Resultado |
| --- | --- |
| Integridad del kit | Coincidieron los ocho SHA-256 del manifiesto y los 11 PNG se compararon byte a byte con el kit. Se revisaron visualmente los recortes y los cinco grupos de conteo. |
| `flutter pub get --offline` y `flutter analyze --no-pub` | Dependencias resueltas y análisis sin hallazgos. |
| `flutter test --no-pub test/units_test.dart` | Dos pruebas aprobadas. El catálogo verifica activos y los cuatro tipos de actividad. El recorrido comprueba un error, aciertos, separación por perfil, reanudación y repetición a 390 × 740 y 1280 × 800 dp con escala de texto de 1,2. |
| `flutter test --no-pub --concurrency=1` | 17 pruebas aprobadas y un fallo en la prueba directa de MJ01. Tras tocar el árbol, la prueba espera `1/3` y el contador no aparece. La prueba de MJ02 y el acceso a los minijuegos desde perfiles pasaron. |
| `flutter run -d windows --no-pub --no-resident` | Compilación y arranque nativo correctos con una carpeta de datos aislada. El recorrido por las unidades se verificó en pruebas de widgets. |
| `flutter build apk --debug --no-pub` | Flutter informó que falta el SDK de Android. La detección de dispositivos tampoco encontró un teléfono ni emulador Android. Quedan pendientes la compilación de APK y la comprobación en un dispositivo. |
