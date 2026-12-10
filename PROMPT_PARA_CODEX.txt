# CODEX — IMPLEMENTAR MJ02 «CONVERSACIONES CON MILA» A PARTIR DEL PAQUETE ENTREGADO

## 0. OBJETIVO Y REGLAS DE SEGURIDAD

Trabaja sobre la **app Flutter EXISTENTE** `mila`, Windows + Android. NO crear un proyecto nuevo ni modificar la lógica de MJ01, perfiles, SQLite/almacenamiento local, intro, bienvenida, módulo Docente, ni los otros cuatro minijuegos. Este paquete es material y datos para MJ02, no un repositorio ejecutable completo.

**Antes de escribir código:** examina el repositorio, estado Git, `pubspec.yaml`, `lib/`, navegación, servicio de persistencia, registro de los seis minijuegos, patrón de Misión 1 de MJ01 y controlador de animación de Mila. Reutiliza los mismos widgets y patrones cuando sea posible. No sobrescribas archivos locales modificados. Haz cambios incrementales y fáciles de revertir. No ejecutar migraciones destructivas ni borrar SQLite. Si detectas dudas de rutas/IDs, informa y elige compatibilidad retroactiva.

## 1. COPIA DE RECURSOS

El ZIP contiene `assets/mila/minijuegos/mj02/` listo para copiar en la raíz del proyecto. Incluye:

- `fondos/mj02_m01_camino.png`, `mj02_m02_vivienda.png`, `mj02_m03_ribera.png` (todos 1672 × 941 y SIN textos).
- `personajes/saluda.png`, `habla.png`, `escucha.png`, `feliz.png` (arte original de Mila reutilizado, no redibujar). Preferir los sprites ya cargados por el proyecto cuando existan.
- `animaciones/saludar`, `hablar`, `celebrar`: cuadros PNG 00-08 y previsualización GIF. Reutilizar motor de animación existente; en ausencia, usar sprites estáticos, sin añadir dependencias innecesarias.
- `ui/` marcos sin texto, panel y globo. NO incrustar textos dibujados en imágenes; los botones y textos serán widgets Flutter, con hitboxes reales.
- `dialogos/mj02_m01.json`, `mj02_m02.json`, `mj02_m03.json`: modelo declarativo.
- `manifest_mj02.json`: navegación entre misiones y ubicación de recursos.

No usar `design/referencias/MJ02_preview_M01.png` ni la infografía de referencia como fondo de app: son láminas conceptuales, no UI ejecutable.

Si los marcos raster no son responsivos, construirlos con `Container`, `BoxDecoration`, bordes cálidos y colores equivalentes, conservando el aspecto MJ01; evitar distorsionarlos.

## 2. ALCANCE FUNCIONAL

Nombre visible: **Conversaciones con Mila** (el nombre general de la plataforma NO debe convertirse en título principal de la bienvenida).

M01 **Nos saludamos** (camino), M02 **Nos conocemos** (vivienda), M03 **Nos despedimos** (ribera). Cada misión tiene 3 desafíos, y cada desafío consta de:

1. Fase **Aprender:** Mila aparece y presenta una expresión en awajún con su traducción en español. Botón «Practicar» para pasar al desafío, sin sumar puntos.
2. Fase **Practicar:** pregunta y exactamente tres opciones tomadas del JSON. Orden puede ser fijo al principio; randomización opcional si mantiene `correct_choice_id`.
3. Respuesta correcta: animación breve de celebración, feedback positivo, actualizar contador en memoria `1/3` → `3/3`, habilitar «Continuar». Guardar avance por perfil mediante servicio existente.
4. Error: explicación amable, sin penalización ni avance; botón «Pista». Tras 2 errores o «Pista» resaltar temporalmente la opción correcta (no seleccionar ni avanzar automáticamente).
5. Al completar el tercer desafío, guardar misión completada y mostrar un panel de cierre; regresar al menú MJ02. No permitir completar solo presionando «Continuar» sin acertar la pregunta.

Usa exactamente los 3 JSON provistos: sin inventar o traducir nuevas expresiones. Todos los textos awajún y glosas son PROVISIONALES y sujetos a validación por la comunidad Nazareth.

`teach.awajun_text` es el texto primario; `teach.spanish_text` es la glosa; `challenge.choices[i].awajun_text` o `.spanish_text` es la opción visible según `choice_kind` (`awajun` o `spanish`). La respuesta correcta está en `challenge.correct_choice_id` (no deducirla por orden). Usa `step_id` y `mission_id` para claves estables.

En primera visita, traducción visible en la fase Aprender; en la fase Practicar mostrar opciones sin pistas automáticas. En replay permitir alternar «Mostrar traducción / Ocultar traducción», manteniendo las preguntas resolubles.

El contador cuenta SOLO desafíos acertados, no tarjetas Aprender. Guardar avance intermedio por perfil con el esquema ya existente; no modificar ni borrar marcas de completado en replay.

## 3. UX Y VISUALES

- Arriba izquierda: volver; centro banner de madera con «Misión 1 – Nos saludamos» / correspondiente; derecha `0/3`, etc.
- Fondo 16:9 `BoxFit.cover` o `contain` sin estirar personajes; `SafeArea` y control de espacio para tamaños pequeños.
- Personaje Mila en lateral ocupando parte del primer plano, nunca tapando el texto ni botones. En pantallas pequeñas, adaptar a layout vertical/responsivo.
- Tarjeta de expresión color crema, texto awajún grande, traducción español secundaria, contraste legible. Panel de 3 opciones en columna o grid según ventana, botones grandes para niños.
- Animar entrada sutil de diálogo, estado `saluda`, `habla`, `escucha`, `feliz`; no interrumpir lectura con movimiento excesivo. Respeta ajustes de movimiento reducido si el proyecto los usa.
- Botón de Pista, reintento, indicador de progreso, salir sin perder progreso.
- Icono existente `assets/mila/iconos/mj_02_conversaciones.png` para menú, si ya lo tiene; no reemplazarlo.
- 2 lenguas escritas (awajún/español), español para instrucciones y feedback. Sin voz, micrófono, TTS, transcripción, puntuación fonética, internet ni llamadas API.

## 4. ESTRUCTURA Y DATOS

Crea modelos y validación JSON tipados y tolerantes a campos opcionales, manejando faltantes sin crashear. No hardcodear diálogos en Widgets. Si el proyecto tiene repositorio genérico de misiones, extenderlo de forma mínima; no duplicar infraestructura ni crear otra base de datos. Añadir definición/registro de MJ02 en menú Aprender y misiones M01–M03 con desbloqueo compatible con la navegación existente. Conserva los identificadores antiguos si hay datos ya guardados en MJ02. Si tu sistema usa nombres alternativos, mapea ambos.

Añadir assets en `pubspec.yaml` de manera no destructiva (sin eliminar entradas previas). Pueden declararse directorios `assets/mila/minijuegos/mj02/fondos/`, `.../personajes/`, `.../ui/`, `.../dialogos/`, `.../animaciones/saludar/`, `.../animaciones/hablar/`, `.../animaciones/celebrar/` y archivo `.../manifest_mj02.json`; comprobar si Flutter acepta el nivel de carpeta según `pubspec` real.

Guardar progreso con transacciones seguras y rutas locales existentes; separar `mission_complete` de `replay_current_step`. Salir/reingresar debe restaurar paso y estado de acierto de forma coherente. No cambiar formatos persistentes sin migración reversible y no destructiva.

## 5. PRUEBAS OBLIGATORIAS

- Ejecuta `python tools/validar_mj02.py` o validación equivalente sobre JSON y rutas.
- Ejecuta `flutter pub get`, `flutter analyze`, `flutter test` (corrige fallos relacionados con tus cambios sin refactorizar indiscriminadamente el repo).
- Ejecuta `flutter run -d windows` si Windows está disponible y genera captura real del juego, señalándola como captura y no como ilustración.
- En Android validar al menos `flutter build apk --debug` cuando sea viable; no afirmar Android comprobado si solo hiciste build o nada.
- Prueba abrir/cerrar/reanudar, 3 misiones de 3 desafíos, contador correcto, opciones correctas aunque cambien de orden, errores, Pista, replay, persistencia independiente en dos perfiles, tamaños de pantalla, y que MJ01 y bienvenida continúan funcionando.
- Revisar botones accesibles, legibilidad, overflows, GIFs no crashean, recursos sin faltantes.

## 6. ENTREGA DE CODEX

Informa: lista de archivos nuevos/modificados, arquitectura elegida, cómo ejecutar, decisiones sobre persistencia, capturas reales si existen, pruebas ejecutadas con resultado, y limitaciones de las pruebas. No describas como «terminado para producción» mientras las traducciones awajún continúen pendientes de validación comunitaria.

**Prioridad:** robustez de app existente > compatibilidad de datos > jugabilidad > coherencia visual > efectos ornamentales.
