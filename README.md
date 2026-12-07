# Exploradores del Multiverso

Aplicación móvil en Flutter para consultar personajes, episodios y ubicaciones de la [API de Rick and Morty](https://rickandmortyapi.com/), guardar personajes favoritos sin conexión y registrar hallazgos con foto y ubicación real del dispositivo. Cada investigador entra con su número de celular y su información se guarda por separado.

## Funcionalidades

- **Inicio de sesión por celular** con verificación simulada: se genera un código de 4 dígitos que se muestra en pantalla.
- **Varias cuentas en un mismo equipo.** Desde el menú de la cuenta se puede:
  - *Cambiar de cuenta*: la sesión queda abierta y al volver no se pide código.
  - *Cerrar sesión*: la próxima vez se pide el código otra vez.
- **Personajes:**
  - Lista paginada con búsqueda por nombre (espera 400 ms después de escribir).
  - Detalle del personaje y lista de los episodios donde aparece.
  - Sin conexión se muestran los personajes que ya se habían consultado con internet, y la búsqueda funciona sobre ellos.
- **Episodios y ubicaciones:** listas paginadas. Al tocar uno se ven sus personajes.
- **Favoritos sin conexión.** Se guardan en SQLite junto con la imagen descargada al equipo, así que siguen disponibles al reiniciar la app sin internet.
- **Hallazgos.** Cada uno se relaciona con un personaje y guarda:
  - la ubicación GPS con su precisión,
  - la fecha,
  - una foto tomada con la cámara o elegida de la galería,
  - una nota opcional.

  La lista y el detalle funcionan sin internet.
- **Errores y estados vacíos.** Hay mensajes distintos para:
  - sin conexión,
  - tiempo de espera agotado,
  - demasiadas solicitudes (429),
  - error del servidor,
  - búsquedas sin resultados.

  En todos los casos aparece el botón para reintentar.

## Requisitos

- Flutter 3.35 o superior (Dart ^3.9.2)
- Android: emulador o dispositivo con Android 5.0+ (`minSdk` de Flutter)
- iOS: macOS con Xcode y CocoaPods (ver [Consideraciones de iOS](#consideraciones-de-ios))

## Instrucciones

```bash
git clone <url-del-repositorio>
cd exploradores_multiverso
flutter pub get
flutter run
```

Generar el APK:

```bash
flutter build apk --release
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.

### Cómo probar

1. Escribe un número de 10 dígitos y toca **Enviar código**. El código simulado aparece en pantalla; escríbelo y toca **Verificar**.
2. Explora las pestañas **Personajes**, **Episodios** y **Ubicaciones**.
3. En el detalle de un personaje, márcalo como favorito o toca **Registrar hallazgo**.
4. Activa el modo avión, cierra la app y vuelve a abrirla. **Favoritos** y **Hallazgos** siguen disponibles, y **Personajes** muestra los que ya se habían consultado.

## Arquitectura

MVVM con `provider`. Las vistas solo observan a su ViewModel y los ViewModels usan los servicios.

```
lib/
├── core/
│   ├── config/        URL base de la API, tiempos de espera y tema visual
│   ├── models/        Personaje, Episodio, Ubicacion, Usuario, Favorito, Hallazgo
│   ├── providers/     Registro de servicios y ViewModels (MultiProvider)
│   ├── services/      ApiClient (Dio), servicios de la API, SQLite y dispositivo
│   └── utils/         Traducción de estados, géneros y textos de la API
├── preferences/       Sesión activa (SharedPreferences)
└── presentation/
    ├── pages/         Login, Inicio, Personajes, Episodios, Ubicaciones, Favoritos, Hallazgos
    ├── viewmodels/    Un ChangeNotifier por pantalla
    └── widgets/       Tarjetas, chips, mensajes de estado y componentes reutilizables
```

### Base de datos local (SQLite)

| Tabla | Contenido |
|---|---|
| `TBL_USUARIOS` | Celular, fecha de registro y si la sesión quedó abierta |
| `TBL_PERSONAJES` | Personajes consultados en la API, con la ruta de su imagen local si es favorito o tiene hallazgos |
| `TBL_FAVORITOS` | Relación usuario–personaje, única por par |
| `TBL_HALLAZGOS` | Usuario, personaje, latitud, longitud, precisión, ruta de la foto, origen (cámara/galería), fecha y nota |

Favoritos y hallazgos se filtran siempre por `idUsuario`, así cada investigador ve solo su información. Las llaves foráneas usan `ON DELETE CASCADE`.

## Decisiones técnicas

| Decisión | Motivo |
|---|---|
| **MVVM + Provider** | Separa la lógica de la vista con poca configuración; es la estructura que ya manejo en otros proyectos. |
| **Dio** | Tiempos de espera configurables y errores tipados (`DioExceptionType`) para convertirlos en mensajes claros. |
| **sqflite** | El reto pide base de datos local; las relaciones usuario–favorito–hallazgo encajan bien en tablas. |
| **SharedPreferences** | Solo guarda el `idUsuario` y el celular de la sesión activa. |
| **Imágenes guardadas en el equipo** | Las imágenes de los personajes favoritos y de los hallazgos se copian a la carpeta de documentos de la app para verse sin internet. |
| **Personajes consultados guardados** | Cada página que llega de la API se guarda en `TBL_PERSONAJES`. Sin conexión la lista se lee de ahí. Solo se guardan los datos: las imágenes se descargan únicamente para favoritos y hallazgos, para no llenar el almacenamiento. |
| **Ubicación solo "mientras se usa"** | El reto no pide seguimiento en segundo plano, así que se pide el permiso mínimo. |
| **Sin permiso de galería en Android** | `image_picker` usa el selector de fotos del sistema, que no requiere `READ_MEDIA_IMAGES`. |
| **Recuperación de la foto** | Si Android cierra la app mientras la cámara está abierta, `retrieveLostData()` recupera la foto al volver a *Nuevo hallazgo*. |
| **Revalidación al volver a la app** | Si el usuario sale a Ajustes para activar la ubicación o un permiso, la pantalla vuelve a intentarlo al regresar (`AppLifecycleState.resumed`). |
| **Verificación simulada visible** | No hay backend ni SMS. El código se genera en el equipo y se muestra para poder probar el flujo. |

### Permisos y contingencias

| Situación | Comportamiento |
|---|---|
| Permiso de cámara denegado | Mensaje explicando por qué se necesita; se puede volver a pedir. |
| Permiso denegado permanentemente | Botón para abrir los ajustes de la app. Para la foto también se puede usar la galería. |
| Ubicación del dispositivo apagada | Mensaje y botón para abrir los ajustes de ubicación. |
| No se obtiene la posición en 15 s | Mensaje y botón para reintentar. |
| Cancelar la cámara o la galería | No pasa nada: se conserva la foto anterior, si había. |
| El permiso cambia mientras la app está abierta | Se revisa otra vez al volver a la app. |
| Sin internet | Personajes muestra los guardados con un aviso; episodios y ubicaciones muestran el aviso con reintento; favoritos y hallazgos siguen funcionando. |

## Consideraciones de iOS

El proyecto se compiló y probó en el simulador de iOS desde macOS. Para correrlo:

1. **Descripciones de permisos.** Ya están en `ios/Runner/Info.plist`:
   - `NSCameraUsageDescription`
   - `NSPhotoLibraryUsageDescription`
   - `NSLocationWhenInUseUsageDescription`
2. **`Podfile` ya configurado.** `ios/Podfile` usa iOS 13.0 como mínimo y activa las macros que necesita `permission_handler`. En iOS ese paquete solo incluye los permisos activados en el `Podfile`; sin ellas, `Permission.camera` y `Permission.locationWhenInUse` regresarían *denegado permanentemente* sin mostrar el diálogo:

   ```ruby
   'PERMISSION_CAMERA=1',
   'PERMISSION_LOCATION_WHEN_IN_USE=1',
   ```

3. **Instalar y correr** en una Mac con Xcode y CocoaPods:
   ```bash
   flutter pub get
   cd ios && pod install && cd ..
   flutter run
   ```
4. **Diferencias de comportamiento:**
   - En iOS, después de negar un permiso una vez, el sistema ya no vuelve a mostrar el diálogo. La app lo trata como *denegado permanentemente* y ofrece abrir Ajustes.
   - iOS permite dar acceso limitado a fotos; la app lo trata como concedido.
   - `retrieveLostData()` solo aplica en Android; en iOS regresa `null`.
   - El simulador de iOS no tiene cámara: para probar la foto hay que usar la galería o un dispositivo físico.
   - Para firmar e instalar en un iPhone se necesita configurar un equipo de desarrollo en Xcode (*Signing & Capabilities*).
