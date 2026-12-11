# ENTREGA ÚNICA PARA CODEX — MILA v3

Este ZIP **NO contiene el proyecto Flutter ni modifica automáticamente el proyecto del usuario**. Contiene assets visuales, 4 clips de animación con 36 fotogramas PNG y documentación consolidada con el contexto del proyecto. El objetivo es que Codex integre el arte **en el código ya existente**, sin reiniciar perfiles ni destruir funcionalidad.

## Qué copiar

1. Localiza la carpeta raíz real `mila/` (allí debe estar `pubspec.yaml`).
2. Antes de copiar, crea un respaldo o commit Git de la versión que funciona (muy importante).
3. **No sobreescribas automáticamente archivos que ya hayas modificado**: compara las rutas y conserva las versiones más recientes de tu proyecto. Los assets de `assets/mila/` son los del kit entregado anteriormente, reunidos aquí para comodidad; puede que ya estén en el proyecto. Si ya tienes una versión mejor, mantenla.
4. Copia carpetas `assets/` y `design/` desde este ZIP al proyecto, **fusionando** directorios. No copies la carpeta superior `Mila_Paquete_Unificado_Codex_v3/` como nivel extra dentro del proyecto.
5. Entrega a Codex **un solo prompt**, el que recibirás en ChatGPT junto a este ZIP; no combine prompts antiguos. Indícale leer `design/BRIEF_UNICO_MILA_V3.md`, `design/ANIMACIONES_MILA_V3.md` y `assets/mila/animaciones/manifest.json`.

## Contenido

- `assets/mila/personajes/mila_guia.png`: personaje estático provisional, originalmente entregado en kit v2.
- `assets/mila/fondos/bagua_rio_estilizado.jpg`: fondo provisional, no representación geográfica exacta autenticada de Nazareth.
- `assets/mila/iconos/mj_*.png`: seis iconos de minijuegos, prototipos.
- `assets/mila/ui_banner_madera.png`: ornamento sin texto.
- `assets/mila/animaciones/manifest.json`: metadatos de clips con dimensiones/duración.
- `assets/mila/animaciones/{saludar,hablar,celebrar,saludar_cuerpo_completo}/00.png..08.png`: fotogramas reales.
- `.../atlas_3x3.png`: atlas opcional, revisar recorte.
- `.../*_vista_previa.gif`: previsualización, no activo de producción.
- `design/BRIEF_UNICO_MILA_V3.md`: decisiones consolidadas de producto, pantalla inicial, navegación, pedagogía, LMS y tesis.
- `design/ANIMACIONES_MILA_V3.md`: contrato técnico y pruebas de animaciones.
- `design/referencias/`: láminas de referencia. **No utilizarlas como pantallas ni incluirlas en `pubspec.yaml`**.

## pubspec.yaml

Agregar en el bloque `flutter: assets:` existente (conserva otras entradas):

```yaml
flutter:
  assets:
    - assets/mila/personajes/
    - assets/mila/fondos/
    - assets/mila/iconos/
    - assets/mila/animaciones/saludar/
    - assets/mila/animaciones/hablar/
    - assets/mila/animaciones/celebrar/
    - assets/mila/animaciones/saludar_cuerpo_completo/
    - assets/mila/ui_banner_madera.png
```

El manifest JSON es metadato de documentación / herramienta; si el código lo lee en runtime, habrá que declarar su ruta individual también.

## Regla de prioridades

El BRIEF V3 prevalece sobre las instrucciones anteriores. No mostrar **Mila** como gran título de la bienvenida aunque las láminas antiguas lo contengan. La intro acaba en <=5 s, Mila aparece al final. Menú 2 módulos. LMS docente separado y remoto **futuro**, no implementado por este paquete.

## Nota de privacidad

No incluimos fotos privadas de la persona real utilizadas para el concepto; solo arte ilustrado autorizado según lo indicado en chat. La publicación o difusión de esos materiales y de voces reales exige revisar la autorización correspondiente.
