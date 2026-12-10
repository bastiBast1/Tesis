# Mila

Prototipo educativo intercultural para estudiantes de primero y segundo grado. El Mapa de Aventuras reúne dos módulos, Aprender awajún y Enseñar en awajún, con tres aventuras cada uno.

## Ejecutar en Windows

Se requiere Flutter con Dart compatible con la restricción de `pubspec.yaml` y las herramientas de compilación de escritorio para Windows. Ejecuta estos comandos desde el directorio que contiene `pubspec.yaml`.

```powershell
flutter pub get
flutter run -d windows
```

Tras instalar las dependencias y compilar, el prototipo usa recursos empaquetados y almacena los perfiles en `%LOCALAPPDATA%/Mila/mila.sqlite`.

## Verificar

```powershell
flutter analyze
flutter test
flutter build windows
```

## Estado del prototipo

- Introducción amazónica de hasta cinco segundos con animación por fotogramas, opción de omitir y soporte de movimiento reducido.
- Creación y selección de perfiles con persistencia local en SQLite mediante Drift.
- Mapa, dos módulos, primera misión jugable en El bosque habla, cinco introducciones y Cuaderno de Aventuras con estado vacío.
- Progreso de la misión guardado por perfil y versión. Quedan pendientes las demás misiones, la persistencia para Android, el LMS docente y la sincronización opcional.

## Documentación

- [Inventario de imágenes y grabaciones](docs/INVENTARIO_RECURSOS_MILA.csv). Filtra por «Pertenece a» para identificar el recurso y usa «Ruta desde mila» para localizarlo. Las filas pendientes identifican grabaciones por preparar y su turno. Para reemplazar arte, conserva el nombre, el formato y la proporción del archivo. Si cambias la ubicación de objetos de MJ01, actualiza sus zonas táctiles. En los atlas de MJ03, conserva la cuadrícula y el orden de los fotogramas.
- [Arquitectura, navegación y archivos movidos](docs/arquitectura/README.md)
- [Metodología propuesta](docs/metodologia/README.md)
- [Pruebas y resultados](docs/pruebas/README.md)
- [Catálogo bilingüe y grabaciones locales](docs/dialogos/README.md)
- [Misión jugable y puntos de control](docs/misiones/README.md)
- [Decisiones de producto V3](design/BRIEF_UNICO_MILA_V3.md)
