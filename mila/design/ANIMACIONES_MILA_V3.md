# MILA — CONTRATO TÉCNICO DE ANIMACIONES v3

Los activos están en `assets/mila/animaciones/` (exactamente cuatro clips, cada uno con 9 `00.png` a `08.png` y un `manifest.json` común). Se incluyeron los archivos GIF para **previsualizar solamente**. Para el runtime Flutter, utilizar los fotogramas PNG en secuencia o un atlas mediante recortes si está verificado, nunca mostrar el GIF-preview como un frame único.

## Clips disponibles

| Clip | Uso inicial | Repetir | Advertencia |
|---|---|---|---|
| `saludar` | Entrada de Mila en la intro/bienvenida | no | medio cuerpo |
| `hablar` | Explicación visible o demo explícita de animación, sin simular voz | sólo durante una acción visual | no es lip-sync real |
| `celebrar` | Logro real o demo de desarrollo | no | no inventar logro |
| `saludar_cuerpo_completo` | Alternativa cuerpo completo | no | encuadre distinto; no mezclar con medio cuerpo en mismo widget |

**Revisar `manifest.json`**, que contiene tamaños/duración por clip. No suponer que los cuatro tienen el mismo tamaño: `saludar` y `hablar` 420×415, `celebrar` 427×422 y cuerpo completo 430×406. Centrar la silueta en contenedor consistente y establecer anclas estables antes de reproducir; hay variaciones de escala entre clips. Usar `BoxFit.contain`, precargar fotogramas, alto máximo responsivo, no estirar proporciones.

## Máquina de estados de personaje (contrato, no afirmar que hay arte para todos)

`idle`, `greeting`, `talking`, `listening`, `explaining`, `pointing`, `helping`, `celebrating`.

Mapeo actual:
- `greeting` -> `saludar` / `saludar_cuerpo_completo` según contexto
- `talking`, `explaining` -> `hablar` (sin sincronización de fonemas)
- `celebrating` -> `celebrar`
- `idle`, `listening`, `pointing`, `helping` -> fotograma estático o imagen `mila_guia.png`, hasta producir sprites válidos

Crear controlador/componente reutilizable independiente de las pantallas. Entradas de estado explícitas, cancelación/retorno a reposo, prevención de animaciones superpuestas, buena gestión de `Ticker`/`dispose`/pérdida de foco, respeto por reducir movimiento. Dejar preparado hook de evento externo que después podrá venir de `VoiceManager`, sin implementar audio ni supuestos falsos de lip-sync.

## Primera aplicación en pantalla

- Intro de <=5s: paisaje primero, Mila aparece **al final** reproduciendo saludo una vez. Debe conservarse el cuadro de reposo en la pantalla inicial.
- Menú: Mila visible, animación discreta al acceder; no saludar cada rebuild.
- Módulos: Mila visible y un gesto ilustrado breve si tiene sentido; respetar el encuadre.
- Los efectos ambientales y de botones son capas separadas, de baja carga CPU/GPU; sin partículas intensas.

## Calidad y restricciones

Estos recursos están **en etapa de prototipo**. Los movimientos de cabeza, brazos y escala pueden variar entre frames y clips; NO afirmar continuidad perfecta ni animación labial sincronizada con audio real. Si un clip se ve mal, mostrar fallback estático y reportarlo con nombre de clip, en vez de estropear la experiencia.

**No automatizar nuevos assets vía red** ni alterar fotografías originales. No introducir nuevas dependencias sin razón técnica. Flutter AnimationController es suficiente en pantallas de UI; reservar componentes Flame para gameplay futuro.

## Aceptación y pruebas

- Precarga sin parpadeos y sin errores `Unable to load asset`.
- Al final del saludo queda Mila visible en pose de reposo.
- Intro no supera 5000 ms; se puede saltar; vuelve correctamente a perfiles con botón.
- El usuario ve una animación con **cambios reales de frames**, no solo oscilación de un PNG.
- Navegación de ida y vuelta sin Tickers duplicados, errores de montaje o `setState() called after dispose`.
- Con movimiento reducido, versión estática funcional.
- Testear `flutter analyze`, `flutter test` y `flutter run -d windows` cuando pueda ejecutarse; reportar lo ejecutado de verdad.
