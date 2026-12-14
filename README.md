# taskflow

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Alcance de TaskFlow

Problema: necesito organizar actividades académicas y saber cuáles faltan.
Usuario objetivo: estudiante que planifica entregas semanales.

### Historias de usuario y criterios de aceptación
1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.
   Criterio: después de confirmar, la tarea desaparece de la lista.

### Modelo de datos
Task: id (entero único), title (texto), description (texto),
priority (Alta, Media o Baja), isCompleted (verdadero/falso),
userId (entero que identifica al usuario de prueba).

### Pantallas previstas
Lista: tarjetas de tareas y acción para crear.
Detalle: información completa y futuras acciones de editar o eliminar.
Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales
La navegación debe tener textos comprensibles.
Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos
GET /tasks        listar tareas
GET /tasks/:id    consultar detalle
POST /tasks       crear tarea
PATCH /tasks/:id  actualizar tarea
DELETE /tasks/:id eliminar tarea

La API concreta se elegirá después. Estas rutas son requisitos, no
direcciones de un servidor ya conectado.

## API de tareas

- **URL exacta consultada:** `https://jsonplaceholder.typicode.com/todos?userId=2`
- **Parámetro `userId` elegido:** `9` (filtra únicamente las tareas pertenecientes al usuario 9 de JSONPlaceholder).
- **Campos que llegan desde la API:** `userId` (entero), `id` (entero), `title` (texto) y `completed` (booleano).
- **Valores que TaskFlow completa por defecto:** Como la API pública no envía descripción ni nivel de importancia, `Task.fromJson` asigna por defecto una descripción estándar (por ejemplo, `'Sin descripción'` o generada desde la API) y una prioridad predeterminada (`'Media'`), además de mapear el campo `completed` hacia `isCompleted`.
- **Persistencia local temporal:** Marcar o desmarcar una tarea como completada (`save`) actualiza únicamente la copia en memoria dentro de `RemoteTaskRepository`; todavía no se envían peticiones `PUT`/`PATCH` al servidor remoto, por lo que al recargar los datos desde la API vuelven a su estado original.


# TaskFlow · Gestión de Estado Asíncrono

## Arquitectura y Estado Asíncrono
- **Estado centralizado (`ChangeNotifier`):** Gestiona los estados de la petición remota (carga, éxito, vacío y error), la lista de tareas y la tarea seleccionada para el detalle.
- **Lectura reactiva (`context.watch`):** Escucha los cambios del `ChangeNotifier` en la interfaz para renderizar el indicador de carga, la lista remota, el estado vacío con **Actualizar** o el estado de error con **Reintentar**.
- **Acciones sin reconstrucción innecesaria (`context.read`):** Dispara operaciones como cargar/actualizar tareas, reintentar tras un fallo o abrir el detalle de una tarea desde eventos de usuario (`onPressed`, `onTap`).

## Comandos de Verificación
Antes de probar y subir el avance, se ejecutaron:

```bash
dart format lib
flutter analyze
flutter run


## Formulario de Nueva Tarea (`TaskFormScreen` y Ruta `/new`)

- **Ruta y navegación:** Se declaró la ruta `/new` en `appRouter` (`lib/app/taskflow_app.dart`) apuntando a `TaskFormScreen` (`lib/features/tasks/presentation/task_form_screen.dart`) y se abrió desde `TaskListScreen` mediante el `FloatingActionButton` (`context.push<TaskDraft>('/new')`)[cite: 2, 3, 4].
- **Validación y campos:** Incluye `Form` con `GlobalKey<FormState>`, controladores de texto (`TextEditingController`) para título y descripción, mensajes de validación personalizados, selector de prioridad y selector de fecha opcional con `showDatePicker` (sin exigir la fecha para guardar)[cite: 2, 5].
- **Retorno de borrador:** Al guardar con datos válidos, se devuelve un `TaskDraft` con `context.pop(draft)` y `TaskListScreen` muestra el `SnackBar` `Formulario válido: <título>` (sin afirmar creación en servidor remoto)[cite: 2, 4].

### Evidencias del formulario

1. **Errores de validación:** Se intentó guardar el formulario con campos vacíos o inválidos para comprobar los mensajes de error bajo cada campo.
   - Captura: `![Errores de validación](evidencias/07_form_errores.png)`
2. **Formulario válido:** Se completaron título, descripción, prioridad y fecha opcional con `showDatePicker` (verificando también que guarda sin fecha).
   - Captura: `![Formulario válido](evidencias/08_form_valido.png)`
3. **Mensaje de retorno:** Al confirmar el formulario válido, se regresó a `TaskListScreen` y se capturó el `SnackBar` de retorno.
   - Captura: `![Mensaje de retorno](evidencias/09_form_retorno.png)`

   ## Operaciones CRUD Remotas (`POST`, `PATCH` y `DELETE`)

- **Comportamiento de JSONPlaceholder:** La API de práctica (`https://jsonplaceholder.typicode.com/todos`) **simula las escrituras** (`POST`, `PATCH` y `DELETE`). Responde con códigos HTTP válidos y el objeto resultante, pero no persiste los cambios de forma permanente en el servidor externo; por ello, `RemoteTaskRepository` y `TasksViewModel` mantienen los cambios en memoria hasta la próxima recarga.
- **Crear (`POST /todos`):** Desde `TaskFormScreen` (`/new`) se valida el formulario, se envía el título al servicio (`title`, `completed: false`, `userId`), se conserva la descripción y prioridad localmente y se muestra el `SnackBar` `Tarea creada` solo después de confirmar el `await` (o `No se pudo crear la tarea` si ocurre un error).
- **Editar (`PATCH /todos/:id`):** Desde `TaskDetailScreen`, el botón **Editar título** abre un `AlertDialog`, valida que el nuevo título tenga al menos 3 caracteres, llama a `updateTask(task.copyWith(title: newTitle))` y muestra `Tarea actualizada` al completarse.
- **Eliminar (`DELETE /todos/:id`):** Antes de borrar, se muestra un `AlertDialog` de confirmación (`¿Eliminar <título>?`). Solo si el usuario confirma (`true`), se ejecuta `deleteTask(task.id)` y se regresa a la lista con `context.pop()`.

### Evidencias (antes y después de cada operación)

1. **Crear tarea (`POST`):**
   - Antes: `![Crear - Antes](evidencias/crear_antes.png)`
   - Después: `![Crear - Después](evidencias/crear_despues.png)`
2. **Editar tarea (`PATCH`):**
   - Antes: `![Editar - Antes](evidencias/editar_antes.png)`
   - Después: `![Editar - Después](evidencias/editar_despues.png)`
3. **Eliminar tarea (`DELETE`):**
   - Antes: `![Eliminar - Antes](evidencias/eliminar_antes.png)`
   - Después: `![Eliminar - Después](evidencias/eliminar_despues.png)`

   # TaskFlow

Aplicación móvil desarrollada en **Flutter** (`Dio`, `Provider` y `GoRouter`) para la gestión de tareas consumiendo la API de práctica **JSONPlaceholder** (`https://jsonplaceholder.typicode.com/todos` con `userId = 9`).

## Arquitectura y Flujo de Datos

- **Capa de red (`TaskApiService`):** Realiza peticiones HTTP con `Dio` (`GET /todos`, `POST /todos`, `PATCH /todos/:id`, `DELETE /todos/:id`).
- **Excepciones comprensibles (`TaskFailure`):** Traduce errores técnicos de red o formato (`DioException` por timeout, código HTTP o falta de conexión, y `FormatException`) en mensajes claros para el usuario sin exponer detalles internos en la interfaz.
- **Repositorio (`RemoteTaskRepository`):** Captura excepciones de red/formato y lanza `TaskFailure` en las consultas (`getTasks`), manteniendo la lista sincronizada en memoria durante la sesión.
- **Estado y asincronía (`TasksViewModel`):** Extiende `ChangeNotifier` y administra los estados de carga (`isLoading`), guardado (`isSaving`), vacío (`isEmpty`), error (`errorMessage`) y lista de tareas (`tasks`).

## Operaciones CRUD Remotas (`POST`, `PATCH` y `DELETE`)

- **Simulación en JSONPlaceholder:** La API de prueba **simula las operaciones de escritura** (`POST`, `PATCH` y `DELETE`). Devuelve respuestas HTTP válidas y los datos simulados, pero no persiste cambios permanentes en el servidor remoto; por ello, las modificaciones se conservan en memoria en el repositorio y el `ViewModel` hasta recargar.
- **Crear (`POST /todos`):** Desde `TaskFormScreen` (`/new`) se valida el formulario, se deshabilita el botón de guardar mientras `isSaving` es `true`, se envía la creación y se muestra un `SnackBar` con `Tarea creada` al completar (o el mensaje de error si falla).
- **Editar (`PATCH /todos/:id`):** Desde `TaskDetailScreen`, **Editar título** abre un `AlertDialog`, valida que el nuevo título tenga al menos 3 caracteres, bloquea acciones duplicadas con `isSaving`, ejecuta `updateTask` y muestra `Tarea actualizada`.
- **Eliminar (`DELETE /todos/:id`):** Desde `TaskDetailScreen`, al pulsar eliminar se abre un `AlertDialog` de confirmación (`¿Eliminar <título>?`). Solo tras confirmar se ejecuta `deleteTask` y se vuelve a la lista con `context.pop()`.

## Evidencias Prácticas

### CRUD (Antes y Después)

1. **Crear tarea (`POST`):**
   - Antes: `![Crear - Antes](evidencias/crear_antes.png)`
   - Después: `![Crear - Después](evidencias/crear_despues.png)`
2. **Editar tarea (`PATCH`):**
   - Antes: `![Editar - Antes](evidencias/editar_antes.png)`
   - Después: `![Editar - Después](evidencias/editar_despues.png)`
3. **Eliminar tarea (`DELETE`):**
   - Antes: `![Eliminar - Antes](evidencias/eliminar_antes.png)`
   - Después: `![Eliminar - Después](evidencias/eliminar_despues.png)`

## Manejo de Errores y Estados Asíncronos

- Estado de error comprensible (`TaskFailure`) y botón **Reintentar**: `![Error comprensible](evidencias/error_task_failure.png)`
- Estado de guardado (`isSaving`) y validaciones de formulario/diálogos: `![Estado guardado y validación](evidencias/estado_guardando_validacion.png)`

# TaskFlow - Pruebas Unitarias y de Widgets

Suite de pruebas automatizadas para **TaskFlow** ejecutada con `flutter test`.

## Pruebas Implementadas

- **Modelo (`test/task_model_test.dart`):** Verifica que `Task.fromJson` convierta correctamente `completed` y asigne valores por defecto a los campos ausentes del JSON (`Sin prioridad (API)`).
- **Fake de repositorio (`test/fake_task_repository.dart`):** Implementa `TaskRepository` en memoria para probar el ViewModel y los widgets sin depender de red ni de JSONPlaceholder.
- **ViewModel (`test/tasks_view_model_test.dart`):** Comprueba que `loadTasks()` deje `isEmpty` en `true` y `errorMessage` en `null` cuando no hay tareas, y que asigne un mensaje claro en `errorMessage` cuando el repositorio lanza una excepción.
- **Widgets (`test/task_widgets_test.dart`):** Valida que `TaskFormScreen` muestre el mensaje de validación al intentar guardar borrador sin título, y que `TaskListScreen` muestre los estados vacío y de error según el estado del `TasksViewModel`.


# TaskFlow - Preferencias Locales y Configuración

Persistencia de preferencias del usuario con `shared_preferences` (`SharedPreferencesAsync`), servicio `UserPreferences`, pantalla `SettingsScreen` y navegación en **TaskFlow**.

## Implementación

- **Servicio (`lib/core/user_preferences.dart`):** Encapsula `SharedPreferencesAsync` con la clave `user_name`, leyendo con `readName()` (valor por defecto `'Estudiante'`) y guardando con `saveName(name)` aplicando `.trim()`.
- **Pantalla (`lib/core/settings_screen.dart`):** Muestra un indicador de carga mientras lee el nombre, valida que no esté vacío al guardar, comprueba `mounted` tras operaciones asíncronas y muestra un `SnackBar` con `'Nombre guardado'`.
- **Ruta y acceso:** Registra la ruta `/settings` en `appRouter` instanciando `SettingsScreen(preferences: UserPreferences(SharedPreferencesAsync()))` y agrega un botón de configuración en `AppBar.actions` de `TaskListScreen`[cite: 6, 7, 8, 9].

# TaskFlow - Búsqueda, Filtrado y Accesibilidad

Implementación de filtrado local en memoria, controles de búsqueda con estado estable y revisión de accesibilidad en **TaskFlow**.

## Implementación

- **Estado de búsqueda en `TasksViewModel` (`lib/features/tasks/presentation/tasks_view_model.dart`):** Agrega `query`, `onlyPending`, `visibleTasks`, `setQuery`, `setOnlyPending` y `clearFilters` para filtrar las tareas ya cargadas en memoria sin realizar nuevas consultas a la API.
- **Controles con foco estable (`lib/features/tasks/presentation/task_search_controls.dart`):** Widget `TaskSearchControls` (`StatefulWidget`) que mantiene su propio `TextEditingController` para conservar el foco durante las reconstrucciones, junto con el interruptor **Solo pendientes** (`SwitchListTile`) y el botón **Limpiar filtros**.
- **Resultados y cero coincidencias (`lib/features/tasks/presentation/task_list_screen.dart`):** Integra `TaskSearchControls` sobre la lista de `visibleTasks` y muestra `'No hay resultados para estos filtros.'` cuando existen tareas cargadas pero ninguna coincide con los filtros activos.
- **Accesibilidad:** Añade `tooltip` descriptivo en todos los `IconButton` de solo icono (`Configuración`, `Actualizar tareas`, `Eliminar tarea`, `Quitar fecha`), mantiene texto e iconos con significado sin depender únicamente del color y soporta texto grande en Android sin ocultar controles ni mensajes.

## Evidencias

- Búsqueda por título, filtro **Solo pendientes** y estado sin coincidencias: `![Búsqueda y filtros](evidencias/busqueda_filtros.png)`
- Revisión de accesibilidad (`tooltip` y tamaño de texto grande en Android): `![Accesibilidad](evidencias/accesibilidad_texto_grande.png)`

## Lista de verificación

- [ ] La app inicia y consulta la API
- [ ] Lista y detalle muestran la tarea correcta
- [ ] Crear, editar y eliminar muestran éxito o error
- [ ] Reintentar recupera una carga fallida
- [ ] Filtros y preferencias funcionan
- [ ] flutter analyze y flutter test terminan bien


## TaskFlow
Problema y usuario objetivo.

## Requisitos
Flutter SDK, Android SDK y un emulador o teléfono.

## Instalación
flutter pub get
flutter run

## Arquitectura
View → ViewModel → Repository → TaskApiService → API.

## API y limitaciones
URL, endpoints, campos JSON y qué cambios son simulados.

## Pruebas
flutter analyze
flutter test

## Capturas
Lista, detalle, formulario y manejo de errores.

