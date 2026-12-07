# Plan de trabajo — Exploradores del Multiverso

## 1. Plan inicial

### Problemas identificados

| # | Problema | Qué implica en la app |
|---|---|---|
| P1 | Encontrar personajes, episodios y ubicaciones es lento y los errores no se entienden | Listas paginadas, búsqueda por nombre y mensajes claros para errores y resultados vacíos |
| P2 | Varios investigadores comparten el mismo equipo | Inicio de sesión por celular con verificación simulada, sesión persistente y datos separados por usuario |
| P3 | Sin internet se pierden los personajes elegidos | Favoritos en base de datos local, con su imagen guardada en el equipo, y personajes consultados disponibles sin conexión |
| P4 | Los hallazgos necesitan evidencia y lugar | Registro con personaje, ubicación GPS real, fecha y foto de cámara o galería, consultable sin internet |
| P5 | Los permisos y la ubicación pueden fallar o cambiar | Manejar permisos concedidos, denegados y bloqueados, GPS apagado y captura cancelada sin que la app se cierre |

### Tareas, prioridades y estimación

| Prioridad | Tarea | Problema | Estimación |
|---|---|---|---|
| Alta | Proyecto base, estructura MVVM y dependencias | — | 0.5 h |
| Alta | Base de datos local (usuarios, personajes, favoritos, hallazgos) | P2, P3, P4 | 1 h |
| Alta | Modelos, cliente HTTP y servicios de la API con manejo de errores | P1 | 1.5 h |
| Alta | Login con verificación simulada y sesión persistente | P2 | 1.5 h |
| Alta | Personajes: paginación, búsqueda y detalle | P1 | 1.5 h |
| Media | Episodios y ubicaciones | P1 | 1 h |
| Alta | Favoritos sin conexión con imagen local | P3 | 1.5 h |
| Alta | Servicio de dispositivo: permisos, ubicación y fotos | P5 | 1 h |
| Alta | Nuevo hallazgo con contingencias de permisos | P4, P5 | 2 h |
| Media | Lista y detalle de hallazgos sin conexión | P4 | 1 h |
| Media | Personajes consultados disponibles sin conexión | P3 | 0.5 h |
| Media | Cambio de cuenta conservando sesiones | P2 | 0.5 h |
| Baja | Diseño visual | — | 2 h |
| Media | Pruebas manuales, corrección de errores y documentación | — | 2.5 h |
| | **Total estimado** | | **18 h** |


## 2. Bitácora

### Orden de ejecución

| Día | Trabajo realizado |
|---|---|
| 04/12 | Proyecto base, estructura MVVM y dependencias. Base de datos con las 4 tablas. Modelos y servicios de la API. Preferencias de sesión. |
| 05/12 | Consulta de usuario en base local y login con verificación simulada. Personajes con paginación y búsqueda. Episodios, ubicaciones y navegación inferior. Detalle de personaje. Favoritos sin conexión. Declaración de permisos y servicio de dispositivo. ViewModel de nuevo hallazgo con contingencias. |
| 06/12 | Pantalla de nuevo hallazgo. Lista y detalle de hallazgos. Cambio de cuenta. Diseño con colores de Rick and Morty, pantalla por pantalla. Personajes de cada episodio y ubicación, y episodios de cada personaje. Corrección de errores encontrados en pruebas. Personajes consultados disponibles sin conexión. Configuración del `Podfile` y compilación en iOS desde macOS. |

### Decisiones

- **MVVM con Provider.** Cada pantalla tiene su `ChangeNotifier`. Los servicios (API, SQLite, dispositivo) se registran una vez en `AppProviders`.
- **SQLite para lo persistente y SharedPreferences solo para la sesión activa.** Los favoritos y hallazgos se consultan siempre con `idUsuario`.
- **Personajes consultados guardados.** Cada página de la API se guarda en `TBL_PERSONAJES`; sin conexión la lista y la búsqueda se leen de ahí. Solo se guardan los datos, no las imágenes, para no llenar el almacenamiento.
- **Tabla de personajes compartida.** Favoritos y hallazgos guardan una copia del personaje para mostrarlo sin internet, sin duplicarlo por usuario.
- **Imágenes en el almacenamiento de la app.** La imagen del personaje se descarga al marcarlo como favorito o al registrar un hallazgo. La foto del hallazgo se copia de la ubicación temporal de `image_picker` a `documents/hallazgos`.
- **Permisos mínimos:** cámara y ubicación "mientras se usa". En Android no se pide permiso de galería porque el selector del sistema no lo necesita.
- **Sesiones por cuenta.** "Cambiar de cuenta" deja la sesión abierta para entrar sin código; "Cerrar sesión" la cierra y la próxima vez pide código.
- **Código de verificación visible.** El reto no requiere SMS real, así que el código se genera localmente y se muestra en pantalla.

### Dificultades y soluciones

| Dificultad | Solución |
|---|---|
| La API regresa un objeto en lugar de lista cuando se piden varios ids y solo hay uno (`/character/1`) | `ApiClient.getVarios` acepta las dos formas y siempre regresa una lista |
| Los favoritos guardados en la base no traen la lista de episodios | Al abrir los episodios de un favorito, primero se consulta el personaje en la API |
| Al salir a Ajustes para dar un permiso o activar el GPS, la pantalla no se enteraba al volver | `WidgetsBindingObserver` vuelve a intentar la ubicación cuando la app regresa (`resumed`) |
| En Android, si el sistema cierra la app con la cámara abierta, la foto se pierde | `retrieveLostData()` la recupera al abrir otra vez *Nuevo hallazgo* |
| Al registrar un hallazgo, la lista no se actualizaba | Se recarga el ViewModel de hallazgos después de guardar |
| Al cambiar de número en el login quedaba un mensaje de error vacío en pantalla | El error se limpia con `null` en lugar de una cadena vacía |
| La API responde 429 si se hacen muchas peticiones seguidas al buscar | Búsqueda con espera de 400 ms y mensaje específico para ese error |


## 3. Pruebas de funcionamiento

Pruebas manuales en emulador Android, en un dispositivo Android físico y en el simulador de iOS.

### Sin internet

| # | Prueba | Resultado esperado | Resultado |
|---|---|---|---|
| I1 | Abrir Personajes con modo avión sin haber consultado nada antes | Aviso "Sin conexión a internet" con botón Reintentar | ✅ |
| I2 | Consultar personajes con internet, cerrar la app y abrirla con modo avión | Se muestran los personajes consultados con el aviso "Sin conexión: se muestran los personajes guardados" | ✅ |
| I3 | Buscar por nombre con modo avión | Filtra entre los personajes guardados | ✅ |
| I4 | Quitar el modo avión y tocar Reintentar | Se carga la lista | ✅ |
| I5 | Buscar un nombre que no existe (ej. "zzzz") | Mensaje de búsqueda sin resultados | ✅ |
| I6 | Abrir Favoritos con modo avión | Se ven los favoritos con sus imágenes | ✅ |
| I7 | Abrir Hallazgos y un detalle con modo avión | Se ven la lista, la foto y los datos | ✅ |
| I8 | Registrar un hallazgo con modo avión | Se guarda: ubicación y foto no dependen de internet | ✅ |

### Persistencia

| # | Prueba | Resultado esperado | Resultado |
|---|---|---|---|
| D1 | Marcar favoritos, cerrar la app por completo y abrirla sin internet | Siguen los favoritos con su imagen | ✅ |
| D2 | Cerrar y abrir la app con la sesión iniciada | Entra directo a Inicio sin pedir código | ✅ |
| D3 | Usuario A marca favoritos y registra un hallazgo; luego entra el usuario B | B no ve la información de A | ✅ |
| D4 | "Cambiar de cuenta" y volver a la cuenta anterior | Entra sin código ("Sesión abierta") | ✅ |
| D5 | "Cerrar sesión" y volver a esa cuenta | Pide el código de verificación | ✅ |
| D6 | Registrar un hallazgo | Aparece al inicio de la lista sin recargar | ✅ |

### Permisos y contingencias

| # | Prueba | Resultado esperado | Resultado |
|---|---|---|---|
| P1 | Conceder cámara y ubicación | Se toma la foto y se obtienen coordenadas con precisión | ✅ |
| P2 | Denegar ubicación | Mensaje explicando por qué se necesita y botón para reintentar | ✅ |
| P3 | Denegar ubicación permanentemente | Botón que abre los ajustes de la app | ✅ |
| P4 | Conceder el permiso desde Ajustes y volver | Se obtiene la ubicación al regresar | ✅ |
| P5 | GPS apagado | Mensaje y botón que abre los ajustes de ubicación | ✅ |
| P6 | Encender el GPS desde Ajustes y volver | Se obtiene la ubicación al regresar | ✅ |
| P7 | Denegar cámara | Mensaje; se puede elegir de la galería | ✅ |
| P8 | Denegar cámara permanentemente | Botón que abre los ajustes de la app | ✅ |
| P9 | Cancelar la cámara o la galería | La app sigue igual, sin cierre | ✅ |
| P10 | Quitar un permiso desde Ajustes con la app abierta | La app se reinicia o vuelve a pedirlo, sin cierre inesperado | ✅ |
| P11 | Activar "No mantener actividades" en opciones de desarrollador, tomar una foto y volver a *Nuevo hallazgo* | La foto se recupera | ✅ |
