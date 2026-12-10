# MILA — Paquete MJ02 para Codex

**Módulo:** Aprender awajún → Minijuego 02 «Conversaciones con Mila»  
**Misiones:** M01 Nos saludamos · M02 Nos conocemos · M03 Nos despedimos  
**Estado:** recursos visuales listos; diálogos de muestra **provisionales**; código Flutter todavía NO modificado.

## Cómo usar el paquete

1. Haz copia o commit de tu proyecto Flutter `mila` y conserva la base de datos/progreso real del usuario.
2. Descomprime este ZIP junto a Codex; **NO lo mezcles a ciegas con la app en ejecución**.
3. Copia el directorio `assets/mila/minijuegos/mj02/` dentro de la raíz de tu proyecto, sin reemplazar otros minijuegos.
4. Abre `docs/PROMPT_CODEX_MJ02.md` y entrega ese texto a Codex con el ZIP o la carpeta descomprimida.
5. Codex debe inspeccionar el proyecto y adaptar importaciones, navegación y persistencia existentes. No se proporciona un proyecto Flutter independiente.
6. Codex debe verificar `pubspec.yaml` y añadir solo assets faltantes; ejecutar pruebas y reportar qué validó.

## Archivos y funciones

- `assets/.../fondos/*.png`: tres paisajes 1672x941 sin textos ni botones.
- `assets/.../personajes/*.png`: poses originales de Mila reutilizadas desde paquetes anteriores, SIN redibujarla.
- `assets/.../animaciones/`: secuencias existentes de 9 cuadros y GIF de vista previa.
- `assets/.../ui/`: marcos originales de MJ01 y globo nuevo, **sin texto**. Flutter dibuja sobre ellos el contenido real y botones táctiles.
- `assets/.../dialogos/*.json`: 3 lecciones, cada una con 3 desafíos evaluativos y sus aciertos.
- `assets/.../manifest_mj02.json`: índice de recursos y misión.
- `design/referencias/MJ02_preview_M01.png`: concepto no jugable para orientar implementación; **NO usar como pantalla**.
- `tools/validar_mj02.py`: validación básica de JSON y rutas; ejecutar con Python 3.

## Datos lingüísticos

Expresiones en awajún NO verificadas para la variante/localidad de Nazareth. Requieren revisión de hablantes competentes (ortografía, traducción, contexto, registro, pronunciación). No se incorporó voz, TTS, IA ni transcripción de audio.

## Restricciones importantes

- No generar nuevas traducciones automáticamente.
- No simular que los diálogos tienen audio.
- Los fondos son arte ambientador, no representación etnográfica documental exacta de las viviendas de Nazareth.
- No sobrescribir datos SQLite, perfiles, introducción, bienvenida, MJ01 ni otros minijuegos.
- En Android, no afirmar compatibilidad sin probar en emulador/dispositivo real.
