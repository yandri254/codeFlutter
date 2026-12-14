# Presentación escrita de TaskFlow

## 1. Proyecto
- Repositorio: https://github.com/yandri254/codeFlutter.git
- APK: Compilado con `flutter build apk --release` en `build/app/outputs/flutter-apk/app-release.apk` (adjunto o disponible en el repositorio según la entrega).
- Problema que resuelve: Ayuda a organizar actividades académicas y tareas pendientes de forma clara en el móvil. Permite consultar el estado de cada tarea, filtrar pendientes o buscar por título y mantener preferencias locales sin perder el foco ni depender de un backend complejo.
- Usuario objetivo: Estudiante o usuario que necesita planificar y revisar sus tareas pendientes desde un dispositivo Android.
- Historial: el repositorio muestra al menos 16 commits del curso.

## 2. Resultado de la aplicación
![Listado remoto de tareas](capturas/01-lista.png)
![Detalle de una tarea](capturas/02-detalle.png)
![Formulario y validación](capturas/03-formulario.png)
![Error recuperable y Reintentar](capturas/04-error.png)

- `capturas/01-lista.png`: Muestra el listado de tareas de TaskFlow junto con los controles de búsqueda, filtro de pendientes y acceso a configuración.
- `capturas/02-detalle.png`: Muestra el detalle de una tarea seleccionada con su información principal y acciones disponibles sobre la tarea.
- `capturas/03-formulario.png`: Muestra el formulario de creación de tarea y su validación cuando los campos obligatorios están vacíos o incompletos.
- `capturas/04-error.png`: Muestra el mensaje de error comprensible ante un fallo de carga y el botón **Reintentar** para recuperar el flujo.

## 3. Cómo funciona
- Arquitectura: View -> ViewModel -> Repository -> TaskApiService -> API.
- API y endpoint utilizado: `https://jsonplaceholder.typicode.com/todos?userId=9` con `GET /todos` para consultar tareas y operaciones de práctica `POST /todos`, `PATCH /todos/:id` y `DELETE /todos/:id`.
- Flujo comprobado: Listar tareas, abrir el detalle de una tarea y crear, editar o eliminar tareas desde la interfaz, además de filtrar resultados y guardar el nombre de usuario con `SharedPreferencesAsync`.
- Pruebas: `flutter analyze` y `flutter test` ejecutados sobre el proyecto sin errores.
- Limitación conocida: JSONPlaceholder simula las operaciones de escritura (`POST`, `PATCH` y `DELETE`), por lo que los cambios se mantienen en memoria durante la sesión pero no persisten de forma permanente en el servidor remoto.
