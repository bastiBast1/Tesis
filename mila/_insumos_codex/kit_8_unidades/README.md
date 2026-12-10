# Mila — Kit visual y léxico de las 8 unidades

Este paquete contiene:
- Las OCHO imágenes aprobadas, copiadas sin modificación, como u01.png...u08.png (SHA256 de los originales incluido en JSON).
- Tres escenas complementarias de la unidad U01 ya generadas previamente.
- `curriculo_visual_8_unidades.json`: correspondencia exacta palabra / ubicación / actividad / traducción awajún provisional.
- `docs/GUIA_VISUAL_Y_VOCABULARIO.md`: tabla legible por unidad.
- `PROMPT_PARA_CODEX.txt`: instrucciones de integración gradual.

INSTALACIÓN SEGURA:
1. Descomprime todo dentro de `_insumos_codex/kit_8_unidades/` bajo la raíz del proyecto Flutter.
2. **NO** reemplaces manualmente `lib/` ni `assets/` del proyecto; Codex inspeccionará qué necesita.
3. Dile a Codex que lea `PROMPT_PARA_CODEX.txt`.
4. Cuando termine la integración, ejecutar `flutter pub get` y `flutter run -d windows`.

ESTADO: Kit de recursos, NO app ejecutable; no integrado/probado contra tu repositorio.

AVISO LINGÜÍSTICO: palabras de fuentes documentales pendientes de validación por hablantes de Nazareth; frases previas se marcan por validar. No existen audios incluidos.
