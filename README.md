# Proyecto final

Aplicación móvil hecha en Flutter para que los trabajadores puedan crear y
consultar solicitudes. El área de Recursos Humanos puede revisar y gestionar
esas solicitudes.

## Para ejecutar el proyecto

Se necesita tener instalado Flutter. Desde la carpeta principal del proyecto:

```powershell
flutter pub get
flutter run
```

## Firebase

El proyecto utiliza Firebase para:

- iniciar sesión y registrar usuarios;
- guardar la información en Cloud Firestore;
- almacenar archivos en Firebase Storage.

La configuración de Firebase está en `lib/firebase_options.dart` y
`android/app/google-services.json`. Las reglas de Firestore se encuentran en
`firestore.rules`.

## Usuarios de Recursos Humanos

El proyecto incluye un script para crear los usuarios internos de RRHH. Para
usarlo, se necesita guardar una clave de servicio de Firebase, de forma local,
con el nombre `service-account.json`.

```powershell
npm install
$env:GOOGLE_APPLICATION_CREDENTIALS = "$PWD\service-account.json"
npm run provision:hr
```

El archivo `service-account.json` no se sube al repositorio porque contiene una
clave privada.

## Comprobar el proyecto

```powershell
flutter analyze
flutter test
```
