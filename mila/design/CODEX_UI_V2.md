# MILA — Corrección visual de interfaz (v2)

## Por qué la versión actual no coincide
Las pantallas reales tienen navegación y perfiles, pero usan fondos pintados de manera sencilla, iconos de Material y no muestran a Mila. La primera entrega sólo incluía collages ilustrados, **no recursos preparados para usar en Flutter**. Este paquete agrega recursos separados: imagen de Mila con transparencia, imagen panorámica provisional basada en la foto de Bagua, iconos provisionales de minijuegos y un banner sin texto.

## Carpeta `assets/mila/`
- `personajes/mila_guia.png`: Mila ilustrada con transparencia; preserva proporciones y no la recortes por la cabeza. Para uso como guía, `BoxFit.contain`.
- `fondos/bagua_rio_estilizado.jpg`: paisaje provisional ilustrado a partir de fotografía aportada del entorno de Bagua (NO es fondo culturalmente autenticado de la comunidad).
- `iconos/mj_01_bosque.png`, `mj_02_conversaciones.png`, `mj_03_relato.png`, `mj_04_matematica.png`, `mj_05_guardianes.png`, `mj_06_detectives.png`: ilustraciones de muestra, recortadas de los prototipos; revisarlas antes de considerarlas finales.
- `ui_banner_madera.png`: textura decorativa SIN texto, reutilizable para títulos mediante `Stack` e `Image.asset` + `Text` de Flutter.

## Layout detallado, para ventana 1280×720 horizontal
Pantallas deben responder a otros tamaños; usar `LayoutBuilder`, `AspectRatio` y `Flexible/Expanded` según sea necesario; no forzar 1280×720.

### 1 Bienvenida
- `Stack`: fondo con `Image.asset('assets/mila/fondos/bagua_rio_estilizado.jpg',fit:BoxFit.cover)`, velo discreto opcional para contraste, personaje Mila a la IZQUIERDA ocupando aprox. 40–45% de la altura visible útil.
- A la DERECHA: encabezado "Mila" grande en banner madera (si se usa), panel crema con subtítulo, botón AMARILLO «Comenzar» con elevación y borde marrón.
- Nada de fondo liso crema con árbol circular como protagonista. El personaje ilustrado DEBE SER visible.

### 2 Perfiles
- Mantener intacta la lógica de perfiles actuales (no borrar ni recrear base de datos). Sustituir sólo presentación: fondo paisaje, panel crema centrado, tarjetas redondas con avatares, botón verde «Crear perfil»; textos legibles.

### 3 Menú principal DOS módulos
- Misma ilustración de fondo + Mila a la izquierda (sin cubrir tarjetas).
- Encabezado tipo madera «¿Qué deseas explorar?».
- DOS tarjetas grandes ubicadas a la derecha:
  - Azul río y crema: `Módulo 1: Aprender awajún` + icono libro y explicación.
  - Naranja cálido y crema: `Módulo 2: Enseñar en awajún` + icono birrete y explicación.
- Tarjetas redondeadas bordes crema generosos, sombras, textos en alto contraste y acciones táctiles reales con `InkWell` o `ElevatedButton`.
- «Cuaderno de Aventuras» debajo; perfil activo arriba.
- **No** pintar solo dos rectángulos crema sobre colinas geométricas.

### 4 Pantalla de cada módulo
- Fondo y cabecera coherentes; Mila pequeña a la izquierda, tres TARJETAS ILUSTRADAS en una fila o grid responsivo a la derecha usando los PNG `mj_XX...`.
- Módulo 1 SOLO: El bosque habla, Conversaciones con Mila, El relato perdido.
- Módulo 2 SOLO: Matemática Mágica, Guardianes del bosque, Detectives del relato.
- No listas verticales tipo configuración ni iconos genéricos sobre botones horizontales.
- Navegación a pantallas intro de minijuego; no programar aún mecánicas.

### 5 Cuaderno de aventuras
- Tablero visual con dos bloques de progreso derivados ÚNICAMENTE de datos persistidos; sin números inventados.

## Reglas técnicas
1. Declarar los assets en `pubspec.yaml` **por subcarpeta**, porque Flutter no incluye automáticamente subdirectorios al declarar una carpeta madre:
   ```yaml
   flutter:
     assets:
       - assets/mila/personajes/
       - assets/mila/fondos/
       - assets/mila/iconos/
       - assets/mila/ui_banner_madera.png
   ```
   No crear un segundo bloque `flutter:` si ya existe; integrar las entradas en el bloque actual.
2. Inspeccionar arquitectura Flutter y adaptar sin borrar modelos, repositorios ni base de datos.
3. Cargar imágenes locales con `Image.asset`, no enlaces web ni una lámina con botones invisibles.
4. Títulos/textos/botones del menú y módulos SON widgets reales, no texto horneado en el PNG.
5. Recursos `assets` NO deben ir en `design/`.
6. No agregar contenido no validado en awajún, símbolos culturales inventados ni resultados ficticios.
7. Mantener versión Windows y preparar disposición responsiva para Android.
8. Ejecutar `flutter pub get`, `flutter analyze`, `flutter test`, `flutter run -d windows` cuando sea posible; no afirmar pruebas no ejecutadas.

## Criterios de aceptación visual
- Bienvenida: Mila se ve al lado izquierdo y paisaje ilustrado como fondo.
- Menú: exactamente DOS tarjetas vistosas con colores azul y naranja, Mila visible.
- Módulos: tres tarjetas con ilustraciones, no una lista de botones blancos.
- Se ven claramente los títulos, no se solapan los controles; fondos decorativos no impiden lectura.
- Perfiles y navegación siguen funcionando después de reiniciar la aplicación.

Importante: el paquete es una **primera entrega de assets provisionales**; el grado de fidelidad todavía dependerá de la maquetación, de los recursos ilustrados definitivos y de las capturas de revisión.
