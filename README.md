# flutter_application_1

A new Flutter project.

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

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
