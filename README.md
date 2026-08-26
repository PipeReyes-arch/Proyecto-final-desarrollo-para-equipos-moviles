# Proyecto final: desarrollo para equipos móviles

Aplicación móvil desarrollada con Flutter para gestionar solicitudes de
trabajadores y su administración por parte del área de Recursos Humanos.

## Aprovisionar usuarios de RRHH

El login usa los usuarios internos `felipe.reyes`, `nicolas.garcia` y
`catalina.amaya`. Para crearlos o actualizarlos en Firebase una sola vez:

1. Descarga desde Firebase Console una clave privada de cuenta de servicio y
	guárdala localmente como `service-account.json`.
2. Desde la raíz del proyecto ejecuta:

```powershell
npm install
$env:GOOGLE_APPLICATION_CREDENTIALS = "$PWD\service-account.json"
npm run provision:hr
```

La contraseña inicial de las tres cuentas es `12345678`. Cambiala después del
primer ingreso desde un proceso administrativo seguro.

## Tecnologías

- Flutter y Dart
- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Node.js para tareas administrativas

## Requisitos

- Flutter instalado y configurado
- Dart incluido con Flutter
- Node.js y npm
- Un proyecto configurado en Firebase

## Instalación

Desde la raíz del proyecto, instala las dependencias:

```powershell
flutter pub get
npm install
```

Después, configura Firebase siguiendo la documentación oficial de FlutterFire
y verifica que los archivos de configuración correspondan a tu proyecto.

## Ejecución

Para iniciar la aplicación en un dispositivo o emulador conectado:

```powershell
flutter run
```

Para comprobar el código con el analizador y las pruebas:

```powershell
flutter analyze
flutter test
```

## Estructura principal

- `lib/`: código fuente de la aplicación Flutter
- `lib/models/`: modelos de datos
- `lib/screens/`: pantallas de la aplicación
- `lib/services/`: servicios de autenticación y acceso a Firebase
- `lib/widgets/`: componentes reutilizables
- `scripts/`: tareas administrativas
- `test/`: pruebas automatizadas

## Recursos

- [Documentación de Flutter](https://docs.flutter.dev/)
- [Aprender Flutter](https://docs.flutter.dev/get-started/learn)
- [Documentación de Firebase para Flutter](https://firebase.google.com/docs/flutter/setup)
