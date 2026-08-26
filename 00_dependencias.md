# Dependencias y configuración Firebase

## Dependencias

Las dependencias ya están declaradas en `pubspec.yaml`. Para restaurarlas, ejecutá esto
desde `C:\Users\piper\Downloads\flutter\flutter_application_1`:

```powershell
flutter pub get
```

## Vincular con Firebase

El archivo `lib/firebase_options.dart` depende de tu proyecto Firebase y no se puede
generar sin autenticar tu cuenta. Con Firebase CLI y FlutterFire CLI instalados:

```powershell
firebase login
$env:Path += ";C:\Program Files\Git\cmd;C:\Users\piper\AppData\Local\Pub\Cache\bin"
Set-Location C:\Users\piper\Downloads\flutter\flutter_application_1
flutterfire configure
flutter pub get
flutter run
```

En `flutterfire configure`, seleccioná el proyecto Firebase existente y la plataforma
Android. El identificador Android configurado actualmente es
`com.example.flutter_application_1`.

## ¿Para qué se usa cada dependencia nueva?
- `url_launcher`: permite que RRHH abra los documentos adjuntos que sube
  el colaborador al crear una solicitud (requisito del manual: "Revisión
  de Información y Adjuntos").
