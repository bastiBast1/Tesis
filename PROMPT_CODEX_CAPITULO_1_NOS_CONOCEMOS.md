# PROMPT ÚNICO PARA CODEX — MILA CAPÍTULO 1 «NOS CONOCEMOS» (VERSIÓN CONCURSO 1.0)

## Contexto obligatorio
Este es un prototipo funcional de la plataforma educativa intercultural **Mila**, destinada inicialmente a estudiantes de 1.º y 2.º grado de primaria, con participación y validación de la comunidad awajún de Nazareth (Imaza, Bagua, Amazonas). El proyecto Flutter/Dart ya existe en Windows/Android, con intro, bienvenida, personaje guía Mila, mapa de aventuras, MJ01, MJ02, perfiles locales y progreso. **NO crear un proyecto nuevo.**

## Instrucciones inmediatas
1. Inspecciona el repositorio real: lib/, assets/, pubspec.yaml, navegación, SQLite/almacenamiento, módulos y tests. No asumas que los archivos de este kit ya están conectados.
2. Lee los adjuntos: `CURRICULO_MILA_8_CAPITULOS_BORRADOR.json` y `PROPUESTA_DE_PALABRAS_POR_UNIDAD.md`.
3. Haz copia de seguridad y controla cambios antes de cualquier refactorización. No borres ni reinicies perfiles o datos.
4. IMPLEMENTA solamente el **Capítulo 1 / U01 — Nos conocemos** como experiencia completa y escalable. Registra las otras unidades como catálogo/plan de contenidos, sin falsificar que ya están implementadas; pueden aparecer bloqueadas o próximas.
5. Reutiliza la estética, personaje y animaciones originales de Mila. Ninguna imagen generada de otro personaje puede sustituir al sprite aprobado.

## Objetivo del capítulo
Que el estudiante pueda identificar saludos, contestar «¿cómo estás?», reconocer una pregunta por su nombre, interactuar en un diálogo breve y recordar expresiones en distintos contextos. No medir aprendizaje únicamente por clicks.

## Lecciones U01 (cuatro, conectadas narrativamente)
- **U01-L01 Mila me saluda:** bienvenida en un sendero de comunidad; presentar saludo de la mañana y asociación situación-expresión. Actividades: observar, elegir, ordenar una mini-secuencia de saludo.
- **U01-L02 ¿Cómo estás?:** diálogo por turnos entre Mila y el niño. Reconocer «Wajuk pujame?» y «Maak pujajai» como *candidatas documentadas pero aún no validadas*. Variar orden de opciones, proporcionar ayuda contextual, registrar intentos.
- **U01-L03 Mi nombre y mis amigos:** escena junto a vivienda comunal, pregunta por el nombre, respuesta guiada y comprensión de referentes. Jamás afirmar una construcción gramatical completa si su composición aún requiere validación. Reutilizar perfil local solo si corresponde, sin publicar información del menor.
- **U01-L04 Mi primera conversación:** una secuencia guiada de 3–5 turnos que combina saludos, bienestar y presentación; una actividad final con elementos repasados. Una despedida solo se habilita en awajún después de estar verificada; en caso contrario, cerrar visualmente sin inventar expresión.

## Expresiones candidatas, NO validadas por hablantes locales
- «Tsawajumek»: saludo matinal (no tratarlo como traducción universal de «hola»).
- «Wajuk pujame?»: «¿Cómo estás?».
- «Maak pujajai»: «Estoy bien».
- «¿Daagmish yaita?»: pregunta por nombre (variantes ortográficas por revisar).
- «Mina daajuk …»: comienzo de presentación (NO completar por gramática inventada).
Estas expresiones deben permanecer en catálogo con `status=documented_candidate_needs_community_validation` y fuente. Mostrar las formas candidatas solo en entorno de demostración interno y con la condición de contenido en revisión en vista docente/metadatos; no confundir evidencia bibliográfica con validación comunitaria. Usar las aprobadas por la comunidad como versión definitiva.

## Vocabulario propuesto (conceptos meta, NO traducciones inventadas)
saludo; nombre; yo; tú; amigo/amiga; niño/niña; bien; gracias; sí; no.
No inventar equivalencias para estas diez entradas: `awajun: null` hasta investigación y validación. No incluir términos sin forma awajún como preguntas evaluables de reconocimiento de awajún.

## Mecánica pedagógica y narrativa
Cada lección sigue el ciclo: **descubrir → comprender → practicar → aplicar → repasar**. Debe incluir actividades reales variadas (escenas táctiles, asociación ilustración/situación, selección de respuesta contextual, minidiálogo con turnos, repaso breve), no únicamente tres preguntas. Proponer 6–10 interacciones breves por lección según material efectivamente validado; no rellenar con preguntas duplicadas o contenido ficticio solo para lograr una cifra. Hacer que Mila salude, hable y celebre mediante las animaciones existentes. Feedback amable, pistas graduales, reintentos sin castigos y contador de progreso real.

## Integración del módulo existente
- Conserva MJ02 «Conversaciones con Mila» y sus misiones actuales; extrae o reutiliza su mecánica de diálogo como actividad de U01 sin borrar rutas ni romper accesos antiguos.
- Conserva MJ01 «El bosque encantado» y todas sus interacciones/progreso; no insertar contenidos de U03 como si ya fueran parte de U01.
- Agrega al mapa un acceso claro a «Capítulo 1 — Nos conocemos» que lleve a sus cuatro lecciones, con estados disponibles/completadas. El menú antiguo debe seguir accesible o migrarse de forma compatible, nunca eliminarse.
- Las ocho unidades pueden verse como capítulos en el mapa, pero U02–U08 deben rotularse claramente como «próximamente» si no están implementadas.

## Diseño visual obligatorio
Preservar **el rostro, ropa, proporciones, poses y estilo original de Mila**, fondos amazónicos existentes, carteles de madera, tonos crema, iconos y animaciones. No colocar una imagen plana de pantalla en lugar de componentes Flutter. Diseñar layouts responsivos usando SafeArea, LayoutBuilder, restricciones de ancho, escalado sin recorte y contenedores con scroll donde corresponda. Probar ventanas Windows estrechas, maximizadas y Android vertical/horizontal cuando proceda. Priorizar letras grandes, botones táctiles amplios, pocos elementos por pantalla y transiciones suaves.

## Audio, micrófono e IA
Si la captura de audio del MJ02 ya funciona, se puede ofrecer como **práctica voluntaria** para grabar, detener, escuchar y repetir. No bloquear lecciones si faltan permisos. No mostrar puntuaciones de pronunciación ni transcripciones inventadas. No sintetizar awajún con TTS español. Activar reproducción de una frase modelo únicamente cuando exista audio auténtico autorizado; de lo contrario, botón deshabilitado con explicación no intrusiva. Dejar interfaz de servicio para modelo de evaluación futuro.

## Contenido estructurado y progreso
Cargar el currículo desde JSON o repositorio de contenido, con IDs estables `U01-L01`, `U01-V01`, `U01-E01`, etc. Distinguir `spanish_concept`, `awajun_candidate`, `awajun_validated`, `source`, `validation_status`, `audio_asset`, `image_asset`, `grade_level` y `lesson_ids`. Mantener el contenido desacoplado de pantallas. Registrar por perfil: lección iniciada, respuestas, reintentos, revisiones y conclusión; no reiniciar ni sobrescribir registros preexistentes. Criterio de logro configurable basado en comprensión en más de un contexto, no solo número de clics. Asegurar funcionamiento offline.

## Docente y calidad del prototipo
La vista docente puede mostrar lecciones y progreso real de un perfil local, sin inventar estadísticas ni eficacia educativa. La marca «contenido lingüístico pendiente de validación» debe estar disponible en documentación/panel docente, aunque no sature las pantallas para niños. Incluir accesibilidad, navegación hacia atrás y manejo de casos sin audio/micrófono.

## Verificaciones antes de declarar terminado
Ejecutar `flutter pub get`, `flutter analyze`, `flutter test`; agregar pruebas para carga JSON, navegación U01, avance de lecciones, progreso persistente, ausencia de traducciones vacías en preguntas y compatibilidad con MJ01/MJ02. Probar manualmente Windows redimensionado/maximizado y Android si hay dispositivos disponibles. Si un comando o plataforma no puede ejecutarse, reportarlo sin afirmar éxito. Proporcionar capturas reales SOLO si la aplicación se ejecutó.

## Entregables
1. Capítulo 1 funcional en Flutter (cuatro lecciones, conectadas desde el mapa); 2. catálogo de 8 capítulos con U02–U08 pendientes; 3. componentes reutilizables para nuevas lecciones; 4. persistencia offline; 5. informe de cambios, pruebas y pendientes de validación lingüística. **No borrar, rediseñar arbitrariamente ni romper el juego anterior.**

## Vocabulario y capítulos futuros
### U01 — Nos conocemos

- **Objetivo:** Saludar, presentarse, responder y participar en intercambios breves.
- **Conceptos a enseñar (selección en español, sin traducción asumida):** saludo, nombre, yo, tú, amigo/amiga, niño/niña, bien, gracias, sí, no.
- **Funciones comunicativas:** saludo de la mañana, ¿cómo estás?, estoy bien, ¿cómo te llamas?, mi nombre es…, despedida (pendiente de registro).
- **Lecciones:** Mila me saluda; ¿Cómo estás?; Mi nombre y mis amigos; Mi primera conversación.

### U02 — Mi familia y comunidad

- **Objetivo:** Reconocer personas y lugares cercanos.
- **Conceptos a enseñar (selección en español, sin traducción asumida):** madre, padre, abuela, abuelo, hermano, hermana, familia, docente, estudiante, comunidad, vecino/vecina, escuela.
- **Funciones comunicativas:** esta es mi familia, ¿quién es?, vamos a la escuela.
- **Lecciones:** Mi familia; Personas de mi comunidad; ¿Quién está aquí?; Visitamos la comunidad.

### U03 — Nuestro entorno

- **Objetivo:** Reconocer elementos de la Amazonía y su entorno inmediato.
- **Conceptos a enseñar (selección en español, sin traducción asumida):** árbol, agua, río, canoa, flor, hoja, ave, pez, mariposa, sol, luna, rojo.
- **Funciones comunicativas:** encuentra el árbol, ¿dónde está el río?, señala la flor.
- **Lecciones:** Los árboles y las plantas; El río y la canoa; Animales del bosque; Los colores de mi entorno.

### U04 — Mi hogar

- **Objetivo:** Reconocer objetos, espacios y rutinas del hogar.
- **Conceptos a enseñar (selección en español, sin traducción asumida):** casa, puerta, techo, canasta, hamaca, olla, plato, taza, asiento, fuego, dormir, comer.
- **Funciones comunicativas:** ¿dónde está?, entra a la casa, vamos a comer.
- **Lecciones:** Mi casa; Objetos de uso diario; En casa; Busquemos en casa.

### U05 — Números y cantidades

- **Objetivo:** Contar, ordenar y comparar cantidades en contexto.
- **Conceptos a enseñar (selección en español, sin traducción asumida):** uno, dos, tres, cuatro, cinco, seis, siete, ocho, nueve, diez, más, menos.
- **Funciones comunicativas:** ¿cuántos hay?, cuenta los objetos, hay más / hay menos.
- **Lecciones:** Contamos del uno al tres; Seguimos contando; Contamos hasta diez; Más o menos.

### U06 — Nuestra vida diaria

- **Objetivo:** Comprender verbos y secuencias de la vida cotidiana.
- **Conceptos a enseñar (selección en español, sin traducción asumida):** despertar, caminar, correr, comer, beber, dormir, jugar, sembrar, recolectar, pescar, ayudar, lavar.
- **Funciones comunicativas:** ¿qué estás haciendo?, vamos a jugar, ayudo en casa.
- **Lecciones:** Al comenzar el día; En movimiento; Actividades de mi comunidad; Así es mi día.

### U07 — Nuestros relatos

- **Objetivo:** Escuchar y comprender narrativas breves culturalmente autorizadas.
- **Conceptos a enseñar (selección en español, sin traducción asumida):** relato, personaje, escuchar, contar, preguntar, responder, bosque, animal, luna, sueño, inicio, final.
- **Funciones comunicativas:** escucha el relato, ¿quién aparece?, ¿qué ocurrió primero?.
- **Lecciones:** Mila cuenta una historia; Personajes y lugares; ¿Qué sucedió?; Volvemos a contar.

### U08 — La gran aventura

- **Objetivo:** Integrar y transferir lo aprendido en distintas situaciones.
- **Conceptos a enseñar (selección en español, sin traducción asumida):** saludo, nombre, familia, comunidad, árbol, río, canoa, casa, uno, cinco, ayudar, relato.
- **Funciones comunicativas:** saluda a un personaje, encuentra un objeto, responde a Mila.
- **Lecciones:** Visitamos a nuestros amigos; Exploramos la ribera; Preparamos nuestra aventura; La misión de Mila.
