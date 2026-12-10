# CODEX — MILA: INTEGRAR LA ESCENA VISUAL APROBADA EN MJ01-M01

**Tarea:** En el proyecto Flutter existente `mila`, implementar el diseño visual aprobado de la misión `MJ01-M01` sin romper la mecánica de juego ya implementada. En este paquete están las imágenes y los datos necesarios.

**NO EMPIECES PROGRAMANDO DESDE CERO.** Primero inspecciona `lib/`, `pubspec.yaml`, assets existentes, el estado de la rama Git y las pantallas actuales. No actúes sobre `main`; si hay cambios pendientes, consérvalos. No sobrescribas ni borres SQLite, perfiles, animaciones o recursos preexistentes.

## 1. Recursos

- Arte jugable limpio: `assets/mila/minijuegos/mj01/mj01_m01_bosque.png` (1672x941).
- Zonas táctiles propuestas: `assets/mila/minijuegos/mj01/zonas_interactivas_mj01.json`.
- Textos provisionales: `assets/mila/minijuegos/mj01/dialogos_mj01_es_provisional.json`.
- Decoración gráfica: `assets/mila/minijuegos/mj01/ui/`.
- Diseño y estilo aprobados: `design/referencias/MJ01_referencia_visual_aprobada.png` y `design/referencias/MJ01_hoja_de_diseno.png`. SOLO referencias, jamás pantallas aplanadas.

## 2. Concepto visual innegociable

**Una sola escena ilustrada**, de la misma calidad y atmósfera que la referencia aprobada, con el árbol grande, la canoa y **una única flor roja integrados en el paisaje**. No mostrar los objetos objetivo como stickers, tarjetas o iconos flotantes. El estudiante debe tocar el OBJETO QUE YA ESTÁ DIBUJADO EN LA ESCENA.

Aplicar zonas invisibles o polígonos transparentes por encima de los objetos, usando `zonas_interactivas_mj01.json`. No dibujar esas zonas en la versión normal. Agregar una bandera de depuración para visualizar los polígonos durante las pruebas.

## 3. Pantalla deseada

- **Arriba izquierda:** botón volver con el estilo redondo crema/madera.
- **Arriba centro:** banner de madera que diga `Misión 1 - Explorando nuestro entorno` y debajo `Objetivo: encuentra el árbol grande` / `Objetivo: encuentra la canoa` / `Objetivo: encuentra la flor roja` según el desafío.
- **Arriba derecha:** contador `0/3`, `1/3`, `2/3`, `3/3` según aciertos.
- **Centro:** escena amazónica de alta nitidez, sin estirar ni deformar.
- **Abajo:** Mila con sus sprites originales y un panel crema de diálogo con bordes dorados, botón `¡Vamos!` / `Pista` / `Continuar` según la fase.

El panel de diálogo debe dejar visible y tocable la flor roja. Colocarlo por debajo de la región de la flor, o adaptar composición/viewport, comprobando que no tape los tres objetivos. El diseño debe ser usable en Windows y adaptable a Android sin alterar proporciones. Si los PNG de marco no funcionan en un tamaño, crear marcos responsivos en Flutter manteniendo el aspecto.

**No utilices como imagen de fondo la referencia que ya trae la interfaz y Mila dibujadas**: texto, paneles y botones deben ser widgets reales.

## 4. Desafíos

1. Árbol grande. Mila: `Mira a tu alrededor. ¿Puedes encontrar el árbol grande?` Solo tocar el árbol suma 1/3.
2. Canoa. Mila: `¡Sigamos explorando! Busca la canoa que está junto al río.` Solo tocar la canoa suma 2/3.
3. Flor roja. Mila: `¡Ahora encuentra la flor roja que está en el bosque!` Solo tocar la flor roja suma 3/3.

Eliminar y sustituir la mecánica anterior de arrastrar una hoja en la Misión 1: ahora el tercero es **buscar una flor roja**, igual que acordamos. No eliminar sistemas reutilizables necesarios para otros juegos.

En caso de error, mostrar el diálogo del catálogo y permitir reintento sin penalización. Tras dos errores o al pulsar Pista, señalar **temporalmente** con un halo o pulso la zona integrada en la imagen (no poner un icono encima permanentemente). Correcto = resplandor breve, estado de Mila apropiado, registrar progreso y permitir continuar. Nunca avanzar por tocar `Continuar` sin resolver el desafío.

Al finalizar, mostrar panel `¡Misión completada!` y navegación de regreso sin perder progreso. No modificar la intro, otros cinco minijuegos o sistemas ajenos.

## 5. Coordenadas y renderizado correctos

Las zonas vienen en coordenadas **normalizadas de 0 a 1 referidas a la imagen completa**, no a toda la ventana. Implementa conversión por la rect real dibujada teniendo en cuenta `BoxFit.contain` o el fit elegido, offsets, zoom y recortes. Prefiere mostrar toda la escena sin recorte cuando sea posible; si se usa `cover`, compensa también el recorte. Evalúa los polígonos con un algoritmo de point-in-polygon, admite varias regiones para el árbol, y añade un modo debug visual.

En pantallas pequeñas, evita que el panel inferior bloquee la flor. Ajusta el diseño y comprueba interacción con touch/ratón.

## 6. Diálogos/idioma/audio

Reutiliza el sistema de diálogos/audio bilingüe del proyecto si existe, o adapta el catálogo JSON de forma mínima; no dupliques componentes ya hechos. Mantener `text_awajun=null` y `audio_awajun_asset=null` hasta obtener validación. No usar TTS simulado, audios inexistentes ni inventar traducciones. Texto actual = **español provisional**. La animación de hablar sin audio no debe fingir reproducción. Reutiliza las animaciones aprobadas de Mila, NO la imagen recortada de las referencias.

## 7. Datos, QA y salida

Mantener guardado por perfil y progreso actual. Preservar datos SQLite (migrar sin pérdida si cambian los IDs o estados de la tercera misión). Revisar que replay/restart no borre la marca de misión completada. Mantener funcionamiento offline en Windows; no afirmar Android verificado si no se ejecutó.

Declarar assets nuevos en `pubspec.yaml`, sin romper los anteriores. Verificar carga en Flutter.

Pruebas mínimas: los polígonos apuntan al objeto correcto, clics dentro/fuera, escalado y resizing, tres aciertos y sus textos, contador 0/3→3/3, errores+pista, diálogo y animación, persistencia por perfil, salir/reanudar, navegación otros juegos. Ejecutar `flutter analyze`, `flutter test`, y `flutter run -d windows` si el entorno lo permite; detallar todo lo que no pudo probarse.

**Entrega:** archivos modificados, captura de la escena ejecutándose, lista de pruebas y pendientes. Asegúrate de que el resultado se parezca visualmente a la referencia aprobada y de que la escena continúe siendo una imagen limpia con objetivos integrados, no una UI hecha de botones sobre un paisaje.
