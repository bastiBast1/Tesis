# Pruebas de Mila

Ejecuta los comandos desde la raíz del proyecto Flutter.

```powershell
flutter pub get
flutter analyze
flutter test
flutter build windows
```

## Resultado de la refactorización

| Comando | Antes | Después |
| --- | --- | --- |
| `flutter pub get` | Completado | Completado |
| `flutter analyze` | Sin incidencias | Sin incidencias |
| `flutter test` | 7 pruebas aprobadas | 7 pruebas aprobadas |
| `flutter build windows` | Compilación Release completada | Compilación Release completada |

El ejecutable Release arrancó en segundo plano y siguió activo durante el intervalo de la introducción. Los 54 archivos de `assets/mila/` coincidieron por SHA-256 con sus copias en el paquete Windows.

## Cobertura automatizada

| Comprobación | Evidencia |
| --- | --- |
| Arranque e introducción | Los widgets de inicio se montan, Mila aparece durante el saludo, cambia de PNG y se habilita la bienvenida al segundo cinco. |
| Control de la introducción | Omisión por puntero y teclado, continuación con un manifiesto pendiente y retorno desde Perfiles sin repetir la intro. |
| Movimiento | Pausa del ambiente al cubrir la ruta o pasar a estado inactivo, reacción del botón al puntero y preferencia de movimiento reducido. |
| Perfiles y navegación | Creación y elección de perfil, recorrido de ambos módulos, acceso a las seis introducciones y apertura del Cuaderno. |
| SQLite | Reapertura de una base temporal con sus perfiles y la última selección. También se comprueba el rechazo de nombres vacíos e identificadores inexistentes. |
| Recursos gráficos | La prueba de la introducción precarga los PNG y comprueba el cambio de fotograma. El recorrido monta las vistas ilustradas de ambos módulos. |

Las pruebas usan SQLite en memoria o un archivo temporal. La comprobación en una sesión de Windows con la conexión desactivada y la persistencia en Android quedan pendientes.
