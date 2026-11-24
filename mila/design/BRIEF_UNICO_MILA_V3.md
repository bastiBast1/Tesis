# MILA — ESPECIFICACIÓN ÚNICA DE PRODUCTO Y DEMO VISUAL (v3)

**Esta es la fuente de verdad para Codex en esta entrega.**
En caso de contradicción con archivos de instrucciones anteriores (`PROMPT_PARA_CODEX.txt`, `CODEX_UI_V2.md`, otros prompts), prevalece este documento y, por encima de él, el estado funcional real del repositorio, que NO debe destruirse. Las imágenes de referencia muestran una dirección artística, no pantallas que deban incrustarse tal cual.

## 0. Realidad del proyecto, qué es y qué no es

Mila es una plataforma educativa intercultural para niñas y niños de **1.º y 2.º grado de primaria**, inspirada en paisajes de **Bagua/Amazonas, Perú**, con la comunidad nativa Nazareth como población objetivo de la tesis. No asumir contenidos awajún ni representaciones culturales específicas como validadas sin aprobación de hablantes/docentes.

**Tecnología acordada:** Flutter y Dart; Flame para minijuegos 2D futuros; SQLite mediante Drift para perfiles y progreso local; Windows primero, Android después. El código actual del proyecto **NO está incluido en este ZIP**. Codex debe inspeccionarlo antes de cambiar nada y adaptar el plan a lo realmente implementado.

**Ya existe según el usuario:** proyecto Windows funcional, bienvenida, selección/creación de perfiles, navegación a dos módulos y pantallas introductorias, diseño ilustrado mejorado. No asumir que el gameplay, el panel LMS, la sincronización o la intro de 5 segundos estén terminados o probados.

## 1. Dirección artística aprobada

Estilo **ilustración 2D tipo cuento/videjuego**, vivo y no corporativo; paisaje ribereño amazónico, río, árboles, cielos y vegetación, madera como ornamento, crema/arena para texto, azul para módulo 1 y naranja para módulo 2. Animaciones ligeras y transiciones naturales.

**Personaje Mila:** guía ilustrada inspirada en persona real con autorización indicada por el usuario para utilizar su apariencia; cabello oscuro largo, gafas como rasgo del dibujo, ropa verde, aspecto juvenil y trato amable. El dibujo de producción debe respetar las imágenes aprobadas, sin utilizar fotos privadas en la aplicación. Autorización para representación no implica automáticamente permiso para clonar su voz.

**Regla innegociable:** `Mila` es el nombre del proyecto y del personaje, **NO el título grande de la interfaz de bienvenida**. Los carteles de referencia que dicen “Mila” son composiciones ANTIGUAS: sustituir el gran título por `¡Bienvenido a la aventura!` o texto equivalente. Puede aparecer el nombre en metadatos del ejecutable, créditos o diálogos, no como encabezado de bienvenida.

No colocar una lámina completa como fondo navegable: los botones, textos, tarjetas, paneles y áreas de toque deben ser **widgets reales Flutter**. Usar recursos gráficos separados `assets/mila/`, con capas de UI. Mantener escala y bordes; no cortar rostro ni piernas de Mila indebidamente.

### 1.1 Referencias incluidas

- `design/referencias/01_REFERENCIA_ELEGIDA_POR_USUARIO.jpg`: composición de cuatro pantallas que el usuario dijo que le gusta. **Cuidado:** contiene antiguo título grande “Mila”; aquí prevalece la regla de no usar ese título.
- `02_VARIANTE_SIN_TITULO_GRANDE.png`: variación de composición de cuatro pantallas que muestra un título de bienvenida de aventura (un letrero pequeño podría contener “Mila”; NO replicarlo como título).
- `03_PERSONAJE_CONCEPTO.png`: ficha artística, NO sprite de producción ni recurso de UI.
- `04_CONCEPTO_4_PANTALLAS_ALTERNATIVO.png`: material visual de apoyo, NO especificación distinta.

## 2. Intro cinematográfica y pantalla de inicio

Al abrir la app, intro **máximo 5 segundos de extremo a extremo**, no splash adicional de 2-3 segundos. Su propósito es ambientar y desembocar en la pantalla de inicio interactiva, no bloquear la navegación ni duplicar pantallas.

0–1.5 s: paisaje amazónico de río y bosque; aparición gradual desde el negro o paisaje; luz suave.
1.5–3.0 s: brillos discretos sobre río, hojas y ave pequeña (solamente si hay recursos; sin inventar fauna exacta de Nazareth).
3.0–4.5 s: **Mila aparece al final** con clip de `saludar` o `saludar_cuerpo_completo`, acorde al encuadre.
4.5–5.0 s: transición a pantalla de inicio **sobre el mismo escenario**, texto `¡Bienvenido a la aventura!`, botón `Elegir mi perfil`. **Sin título principal “Mila”.**

La intro debe poder omitirse mediante clic/toque/tecla, respetar reducir movimiento y fallos de recursos, y nunca impedir entrar a perfiles. Temporizador controlado y cancelado correctamente al salir; no iniciar animaciones duplicadas por rebuild. Al final la pantalla **permanece con Mila visible** y espera al usuario; el botón sí conduce a perfiles. No enviar automáticamente al perfil en paralelo si está visible el botón. La intro se reproduce una vez por arranque, no en cada regreso desde un módulo.

Como los fondos disponibles son todavía imágenes estáticas provisionales, los detalles ambientales se realizarán por **capas independientes** y pocos efectos ligeros; no afirmar que existe un vídeo cinematográfico terminado. Los GIF provistos de sprites son animaciones del personaje, no un vídeo completo de intro.

## 3. Flujo y pantallas de estudiante

1. Intro y pantalla de bienvenida animada (regla anterior).
2. Selección/creación de perfil local; conservar ID, alias, SQLite y persistencia ya existentes. Nunca mostrar datos reales de terceros de los bocetos como contenido precargado.
3. **Menú principal:** DOS tarjetas GRANDES, no seis opciones mezcladas:
   - Azul **Aprender awajún**: aprendizaje de la lengua, expresiones y relatos.
   - Naranja **Enseñar en awajún**: contenidos escolares presentados en awajún. **Este módulo también es para estudiantes**; NO es el panel docente LMS.
   Mila como guía a la izquierda, tarjeta de perfil real y acceso al Cuaderno de Aventuras.
4. Módulo 1, sólo tres tarjetas ilustradas: MJ-01 El bosque habla; MJ-02 Conversaciones con Mila; MJ-03 El relato perdido.
5. Módulo 2, sólo tres tarjetas ilustradas: MJ-04 Matemática Mágica; MJ-05 Guardianes del bosque; MJ-06 Detectives del relato.
6. Intro individual de juego con título, descripción validada y botón volver. **Gameplay todavía no requerido** en esta entrega de integración de animaciones.
7. Cuaderno de Aventuras: progreso real si existe, caso contrario estado vacío; prohibidos puntajes, logros o misiones completadas inventados.

Estética: tarjetas con marcos redondeados crema, fondo de selva visible, detalles de madera, iconos `mj_*.png` con relación correcta y flechas grandes; layout adaptado a Windows/Android (sin desbordamiento). Interacciones reales en Flutter.

## 4. Contenido educativo y juegos previstos, NO implementados por la entrega

**Aprender awajún**
- El bosque habla: explorar el bosque, escuchar y reconocer elementos.
- Conversaciones con Mila: diálogo interactivo ramificado; grabación oral optativa en el futuro.
- El relato perdido: secuenciar acontecimientos en relato; relatos culturales requieren aprobación.

**Enseñar en awajún**
- Matemática Mágica: conteo, patrones, lógica, tareas de números en awajún.
- Guardianes del bosque: observación y ciencias del ambiente.
- Detectives del relato: pistas, comprensión oral e inferencias.

Todos comparten perfiles/progreso, contenido versionado y guía de voz. No agregar palabras inventadas en awajún ni pretender que existe IA/ASR funcional. Los recursos de audio requieren grabación/validación y consentimientos propios.

## 5. LMS ligero para docentes, SIN mezclar con módulo 2

**Decisión de producto reciente:** se quiere un LMS simple para docentes, de gestión de grupos, tareas asociadas a misiones ya existentes y consulta de progreso. El alumno mantiene el videojuego y tendrá una sección `Mis misiones` para tareas recibidas, sin bloquear exploración libre.

Flujo previsto: docente autorizado -> grupo o estudiante -> misión existente/versionada -> fecha opcional -> guardar asignación -> estudiante la ve -> realiza misión -> progreso registrado -> docente consulta reporte.

**Punto crucial de arquitectura:** se acordó inicialmente OFFLINE ONLY; luego el usuario decidió contemplar **transferencia opcional por internet** para publicar tareas desde el dispositivo del docente y recuperar resultados. Por ello la meta de arquitectura pasa a **OFFLINE-FIRST con sincronización remota FUTURA**. NO afirmar que la sincronización existe; NO crear ahora servidor, claves secretas, cuentas infantiles en nube ni respaldos inexistentes. Mantener SQLite local como fuente del uso offline; separar repositorios/puertos para sincronizar después, con identificación segura de dispositivos/usuarios, privacidad infantil, estados de conexión verificables, deduplicación e idempotencia. Hasta que exista sincronización real, un docente sólo ve perfiles del MISMO dispositivo.

Docentes deben tener acceso restringido de forma real, no una etiqueta visual; credenciales no planas. No inventar progreso ni conservar audios infantiles por defecto. No enviar información infantil a nube sin permiso y marco ético correspondiente.

## 6. Investigación y límites

La plataforma puede respaldar tesis de Ingeniería de Sistemas (construcción/evaluación tecnológica) o de Ingeniería Industrial (mejora medible del proceso de asignación, seguimiento y consulta de resultados). **No cambiar la app para acomodar dos tesis**. El usuario consultará aceptación institucional. No prometer que se puede presentar el mismo trabajo sin reglas o autorizaciones académicas.

## 7. Prioridades de implementación (muy importante)

**ESTA ENTREGA:** inspeccionar código y assets, integrar de forma fiel la intro de <=5 s y animaciones reales de Mila, sin romper pantalla inicial/perfiles/módulos. Si parte ya existe, corregir en vez de duplicar. Mantener efectos sutiles de botones/tarjetas y ambiente ligero.

**POSTERIOR:** validar consistencia visual/temporal; crear sprites más homogéneos, intro más cinematográfica, gameplay primer juego, progreso real, LMS docente local, sincronización opcional por internet y Android. No intentar implementarlo todo en una sola tanda.

**Prohibiciones:** borrar o migrar destructivamente SQLite, reescribir navegación, usar screenshots como UI, inventar audios awajún, usar imágenes privadas originales como assets públicos, añadir sincronización sin autorización, afirmar pruebas no realizadas.
