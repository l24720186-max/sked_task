# Reporte Técnico del Proyecto: Sked & Task (`sked_task`)

> Documento de análisis integral del estado actual del proyecto **Sked & Task**, generado tras la inspección completa de `pubspec.yaml`, configuración del repositorio, `lib/`, `test/`, `android/app/src/main/AndroidManifest.xml`, `docs/` y `assets/`.

---

## 1. Resumen General y Stack Tecnológico

**Sked & Task** (`sked_task`, versión `1.0.0+1`) es una aplicación móvil y multiplataforma construida en **Flutter / Dart** orientada a estudiantes para gestionar en un solo lugar sus **materias**, **horarios de clase con control de asistencia**, **tareas** y **apuntes organizados en carpetas**. Toda la interfaz de usuario y los mensajes están en **español**, y la aplicación funciona completamente **offline-first** (sin backend ni base de datos remota; toda la información reside en el dispositivo del usuario).

### Arquitectura y Gestión de Estado
- **Organización por características (*feature-first*):** La lógica de negocio y pantallas se agrupan por dominio funcional bajo `lib/features/` (`subjects`, `schedules`, `tasks`, `notes`, `sync_backup`), mientras que las utilidades transversales, servicios, tema y widgets compartidos viven en `lib/core/`.
- **Gestión de estado nativa (`ChangeNotifier`):** No utiliza paquetes externos de gestión de estado (`Provider`, `Riverpod`, `BLoC`, etc.).
  - `ThemeController` se instancia en `_MyAppState` (`lib/main.dart`).
  - Los cuatro controladores académicos (`SubjectController`, `TaskController`, `ScheduleController` y `NoteController`) junto con `BackupStorageService` y `ReminderService` se crean una sola vez en `_MainNavigationScreenState` (`lib/main.dart`) y se inyectan explícitamente por constructor hacia cada pantalla.
  - Las vistas escuchan cambios mediante `ListenableBuilder` y `Listenable.merge(...)`.

### Almacenamiento, Persistencia y Respaldos
- **Persistencia local reactiva (`shared_preferences`):** `BackupStorageService` (`lib/core/services/backup_storage_service.dart`) adjunta listeners a los cuatro controladores académicos. Cada vez que cualquiera emite `notifyListeners()`, se serializa su lista completa a JSON y se guarda automáticamente en `SharedPreferences`.
- **Preferencias independientes:** `ThemeController` y `ReminderService` gestionan sus propias claves en `SharedPreferences` de forma separada, por lo que no se incluyen en el archivo de respaldo ni se borran al reiniciar el ciclo escolar.
- **Respaldo y restauración portátil (`.json`):** Exportación e importación de un archivo `.json` único mediante `file_picker`, `share_plus` y `path_provider`, con validación estructural previa (`BackupStorageService.parseBackup`) antes de aplicar cualquier cambio.

### Stack de Dependencias Principales (`pubspec.yaml`)
- **SDK Dart:** `^3.13.5` (Flutter Material 3 con `uses-material-design: true`).

| Paquete | Versión | Uso en el proyecto |
| :--- | :--- | :--- |
| `google_fonts` | `^6.2.1` | Tipografía global `Plus Jakarta Sans` (`AppTheme.build`). |
| `flutter_animate` | `^4.5.2` | Animaciones de entrada en `SplashOverlay`, `EmptyStateWidget`, tarjetas analíticas y listas de notas. |
| `flutter_slidable` | `^5.2.0` | Acciones deslizables (editar/eliminar) en `TaskTile`. |
| `toastification` | `^3.2.2` | Notificaciones visuales flotantes (*toasts*) en `SettingsScreen` y `BackupStorageService`. |
| `shared_preferences` | `^2.5.6` | Almacenamiento local clave-valor de datos académicos, tema y configuración de recordatorios. |
| `file_picker` | `^13.4.0` | Selección y guardado nativo de respaldos `.json` (compatible con Drive/iCloud/sistema de archivos). |
| `share_plus` | `^13.3.1` | Compartir respaldos `.json` como archivo en móvil y resúmenes de texto formateados (`ShareSummaryService`). |
| `path_provider` | `^2.1.6` | Obtención de directorio temporal para adjuntar respaldos `.json` al compartir desde móvil. |
| `flutter_local_notifications` | `^23.0.4` | Programación local de recordatorios diarios (Android/iOS) con canales diferenciados por tono. |
| `timezone` | `^0.11.2` | Cálculos de fechas zonales (`tz.TZDateTime`) para programar notificaciones. |
| `flutter_timezone` | `^5.1.1` | Detección de la zona horaria local del dispositivo (con respaldo por desfase horario). |
| `cupertino_icons` | `^1.0.8` | Iconografía estándar de iOS declarada en `pubspec.yaml`. |
| `flutter_lints` | `^6.0.0` | Reglas de análisis estático activadas en `analysis_options.yaml` (`dev_dependencies`). |

---

## 2. Estructura de Carpetas

```text
Sked_Task/
├── GEMINI.md                                  # Reglas de trabajo del proyecto (idioma, git, .gitignore)
├── CLAUDE.md                                  # Guía técnica de arquitectura y convenciones
├── README.md                                  # Plantilla base de proyecto Flutter
├── pubspec.yaml                               # Dependencias y metadatos (v1.0.0+1)
├── analysis_options.yaml                      # Linter (flutter_lints) excluyendo plataformas y build/
├── android/app/src/main/AndroidManifest.xml   # Permiso RECEIVE_BOOT_COMPLETED y receivers de notificaciones
├── docs/                                      # Carpeta de documentación (antes vacía; aloja este reporte)
├── assets/                                    # Carpeta de recursos estáticos (actualmente vacía)
├── lib/
│   ├── main.dart                              # Punto de entrada, MyApp, Splash, NavigationBar (5 tabs) y SettingsScreen
│   ├── core/
│   │   ├── services/
│   │   │   ├── backup_storage_service.dart    # Persistencia reactiva en SharedPreferences y backup/restore JSON
│   │   │   ├── reminder_service.dart          # Recordatorios programados (tarde anterior) en Android/iOS
│   │   │   └── share_summary_service.dart     # Generador de resúmenes en texto (formato WhatsApp/Telegram)
│   │   ├── theme/
│   │   │   ├── app_theme.dart                 # 8 paletas Material 3, tintado cálido claro y Plus Jakarta Sans
│   │   │   └── theme_controller.dart          # Estado y persistencia de ThemeMode y AppPalette
│   │   └── widgets/
│   │       ├── delete_confirmation_dialog.dart# Diálogo reutilizable para confirmar eliminaciones
│   │       ├── empty_state_widget.dart        # Vista reutilizable de estado vacío con scroll seguro y animación
│   │       ├── module_title_badge.dart        # Cápsula uniforme de título en AppBar
│   │       └── splash_overlay.dart            # Animación de bienvenida (~1.7 s + fade out de 450 ms)
│   └── features/
│       ├── subjects/
│       │   ├── subject_model.dart             # Modelo SubjectModel (id, name, teacher, color, icon)
│       │   ├── subject_controller.dart        # CRUD en memoria de materias
│       │   └── views/
│       │       └── subject_screen.dart        # Lista de materias, diálogo CRUD, tarea rápida y panel con gráficas
│       ├── schedules/
│       │   ├── schedules_model.dart           # Modelo ScheduleModel (bloque semanal + asistencias/faltas)
│       │   ├── schedules_controller.dart      # CRUD, filtro por día y métricas globales de asistencia
│       │   └── views/
│       │       ├── schedules_screen.dart      # Vista por día, tarjetas con +Asistí/+Falté y panel de asistencia
│       │       └── schedules_form_screen.dart # Bottom sheet ScheduleFormSheet (alta multidía y edición)
│       ├── tasks/
│       │   ├── tasks_model.dart               # Modelo TasksModel + enum RepeatOption
│       │   ├── tasks_controller.dart          # CRUD, recurrencia, filtros combinados y métricas semanales
│       │   ├── tasks_view.dart                # [Archivo vacío / placeholder]
│       │   └── views/
│       │       ├── tasks_screen.dart          # Lista filtrable de tareas y panel de rendimiento
│       │       ├── tasks_form_screen.dart     # Pantalla de alta/edición de tareas + materia rápida
│       │       └── widgets/
│       │           └── task_tile.dart         # Tarjeta deslizable (Slidable) con checkbox y acciones
│       ├── notes/
│       │   ├── note_model.dart                # Modelos NoteFolderModel y NoteModel
│       │   ├── note_controller.dart           # CRUD de carpetas/notas, búsqueda y pin
│       │   ├── note_rich_text.dart            # Parser, renderizado (RichNoteText) y editor enriquecido propio
│       │   ├── notes_controller.dart          # [Archivo vacío / placeholder]
│       │   ├── notes_model.dart               # [Archivo vacío / placeholder]
│       │   ├── notes_view.dart                # [Archivo vacío / placeholder]
│       │   └── views/
│       │       ├── notes_screen.dart          # Explorador por materia/carpeta, búsqueda, notas y resumen
│       │       ├── note_form_screen.dart      # Editor de nota con barra de formato y selector de carpeta
│       │       ├── notes_detail_screen.dart   # [Archivo vacío / placeholder]
│       │       └── widgets/
│       │           └── note_format_toolbar.dart # Barra de herramientas (B, I, U, resaltado, viñetas)
│       └── sync_backup/
│           └── sync_controller.dart           # [Archivo vacío / placeholder]
└── test/
    ├── backup_parse_test.dart                 # Pruebas unitarias de parseBackup (válido, corrupto, ajeno, incompleto)
    ├── note_rich_text_test.dart               # Pruebas unitarias de RichNoteEditingController y noteToPlainText
    ├── reminder_content_test.dart             # Pruebas unitarias de buildReminderContent
    └── widget_test.dart                       # Plantilla por defecto de Flutter (contador); obsoleta frente a la app
```

---

## 3. Capacidades y Funcionalidades Actuales

### 3.1. Shell Principal, Splash y Ajustes (`lib/main.dart`)
- **Arranque y carga inicial:** `MyApp` carga las preferencias visuales (`_themeController.load()`). `_AppShell` superpone `SplashOverlay` (1700 ms de animación + 450 ms de desvanecimiento) sobre `MainNavigationScreen` mientras `_backupStorageService.loadAllLocally()` lee `SharedPreferences` y encadena `_reminderService.init()`.
- **Navegación inferior:** `NavigationBar` de Material 3 con 5 destinos: **Horarios**, **Tareas**, **Notas**, **Materias** y **Ajustes**, con `AnimatedSwitcher` (300 ms) y retroalimentación háptica (`HapticFeedback.selectionClick()`).
- **Pantalla de Configuración (`SettingsScreen`):** Centraliza tres hojas modales (*bottom sheets*):
  1. **Tema visual:** Selección de modo (`Sistema`, `Claro`, `Oscuro`) y paleta de acento (`_PaletteSwatch` mostrando vista previa dividida claro/oscuro).
  2. **Recordatorios:** Activación/desactivación con solicitud de permiso del sistema, selector de hora, selector de tono (`Sonido del sistema`, `Solo vibración`, `Silencioso`) y botón de notificación de prueba. Se deshabilita automáticamente fuera de Android/iOS.
  3. **Datos y Almacenamiento:** Contadores en vivo de registros locales (`Materias`, `Clases`, `Tareas`, `Notas`), exportación/importación `.json`, acceso a **Compartir como mensaje** y **Reiniciar ciclo / Eliminar todo** (protegido con doble diálogo de confirmación).

### 3.2. Módulo de Horarios y Asistencia (`lib/features/schedules/`)
- **Visualización semanal:** Selector horizontal de días (`Lunes` a `Domingo`; por defecto selecciona el día actual entre lunes y viernes, o lunes si es fin de semana).
- **Gestión de bloques (`ScheduleFormSheet`):**
  - Al crear un bloque nuevo permite seleccionar **múltiples días** mediante `FilterChip` o el atajo **Lun - Vie**, generando un `ScheduleModel` independiente por cada día seleccionado.
  - Al elegir una materia en el desplegable, autorrellena el campo docente si la materia tiene profesor asignado. Incluye botón `+` de **Nueva Materia Rápida**.
  - Valida que exista materia, al menos un día y que la hora de fin sea posterior a la de inicio. Si aula o docente quedan vacíos, asigna `'Sin Aula'` / `'Sin Profesor'`.
  - Al editar un bloque existente permite cambiar día, horario, aula, docente y ajustar manualmente o reiniciar los contadores `attendedCount` y `missedCount`.
- **Control rápido de asistencia:** Cada tarjeta de clase incluye los botones `+ Asistí` y `+ Falté`, además del cálculo de duración (`formattedDuration`).
- **Panel de Control de Asistencia (responsivo):** En pantallas anchas (`>= 720 px`) se muestra a la derecha (1/3 del ancho); en móvil se colapsa en un `ExpansionTile` inferior. Contiene:
  - `AttendancePieChartCard`: Indicador circular animado con porcentaje global de cumplimiento.
  - `AttendanceBarChartCard`: Comparativa visual entre sesiones asistidas y faltas.
  - `AttendanceStatusCard`: Diagnóstico automático que alerta cuando la asistencia global cae por debajo del **80%**.
- **Flujo de datos:** `ScheduleScreen` / `ScheduleFormSheet` $\rightarrow$ `ScheduleController` (`addSchedule`, `addSchedules`, `updateSchedule`, `deleteSchedule`, `incrementAttendance`, `incrementAbsence`) $\rightarrow$ `notifyListeners()` $\rightarrow$ `BackupStorageService` guarda en `SharedPreferences` y `ReminderService` reprograma avisos (con debounce de 800 ms).

### 3.3. Módulo de Tareas (`lib/features/tasks/`)
- **CRUD completo:** Creación y edición en pantalla completa (`TasksFormScreen`) con título (obligatorio), descripción opcional, selector de materia (con botón `+` de **Nueva Materia Rápida**), fecha de entrega (`DatePicker` entre 2020 y 2030) y opción de repetición (`RepeatOption`: ninguna, diaria, semanal, mensual).
- **Interacción en lista (`TaskTile`):**
  - Deslizamiento lateral izquierdo/derecho con `flutter_slidable` para editar o eliminar (con confirmación mediante `showDeleteConfirmationDialog`).
  - Checkbox de completado con animación de escala/tachado.
- **Recurrencia automática:** Al marcar como completada una tarea con `repeatOption != RepeatOption.none`, `TaskController.toggleTaskStatus` crea automáticamente una nueva instancia pendiente para la siguiente fecha (+1 día, +7 días o +1 mes).
- **Sistema de filtros combinados:**
  - Por estado (`SegmentedButton`: `TODAS`, `PENDIENTES`, `COMPLETADAS`).
  - Por materia (desplegable generado dinámicamente desde `availableSubjectIds`).
  - Por fecha (`all`, `today`, `thisWeek`, o fecha específica con `showDatePicker`).
  - Botón rápido para limpiar todos los filtros activos.
- **Panel de Rendimiento:** Muestra avance general porcentual (`TaskPieChartCard`), comparativa de volumen de tareas entre semana pasada y esta semana (`TaskBarChartCard`), y tarjeta motivacional dinámica (`EncouragementCard`).
- **Flujo de datos:** `TasksScreen` / `TasksFormScreen` $\rightarrow$ `TaskController` $\rightarrow$ `notifyListeners()` $\rightarrow$ reconstrucción de lista/panel + auto-guardado en `BackupStorageService` + reprogramación en `ReminderService`.

### 3.4. Módulo de Notas (`lib/features/notes/`)
- **Organización jerárquica:**
  - Filtro superior por materia (`Todas` o una materia específica mediante chips con ícono y color).
  - Dentro de una materia seleccionada se pueden crear, renombrar y eliminar **carpetas** (`NoteFolderModel`). Al eliminar una carpeta, sus notas no se borran: pasan a ser **notas sueltas** (`folderId = null`).
  - Ordenamiento automático de notas: primero las fijadas/importantes (`isPinned == true`), y dentro de cada grupo por `updatedAt` descendente.
- **Búsqueda en tiempo real:** La barra de búsqueda filtra globalmente todas las notas por coincidencia en `title` o `content` (`NoteController.search`).
- **Editor de texto enriquecido propio (`note_rich_text.dart` y `NoteFormatToolbar`):**
  - Almacena el contenido como `String` plano con marcas ligeras compatibles con texto antiguo y JSON: `**negrita**`, `*cursiva*`, `__subrayado__`, `==resaltado==` y viñetas `- ` al inicio de línea.
  - `RichNoteEditingController` renderiza el formato **en vivo** dentro del `TextField` atenuando visualmente las marcas sin desfasar el cursor, soporta múltiples líneas y continúa/finaliza listas con viñetas automáticamente al presionar `Enter`.
  - `RichNoteText` y `noteToPlainText()` renderizan tarjetas de lectura o convierten a texto limpio respectivamente.
- **Panel de Resumen de Apuntes:** Totales (`Notas`, `Carpetas`, `Destacadas`), barras de progreso de distribución de notas por materia y tarjeta motivacional.
- **Flujo de datos:** `NotesScreen` / `NoteFormScreen` $\rightarrow$ `NoteController` $\rightarrow$ `notifyListeners()` $\rightarrow$ `BackupStorageService` persiste carpetas y notas en `SharedPreferences`.

### 3.5. Módulo de Materias (`lib/features/subjects/`)
- **CRUD de asignaturas (`SubjectScreen`):** Creación y edición mediante diálogo modal con nombre, docente opcional, 8 colores predefinidos y 8 íconos Material (`book_rounded`, `code`, `storage`, `calculate`, `science`, `palette`, `language`, `history_edu`).
- **Acceso rápido a tareas:** Cada tarjeta de materia incluye un botón (`add_task_rounded`) para crear una tarea pre-vinculada a esa materia (`_showAddTaskForSubjectDialog`).
- **Layout adaptable:** En móvil (`< 720 px`) alterna entre la vista de **Materias** y **Resumen** mediante un `SegmentedButton`, usando FAB; en escritorio/tablet muestra dos columnas (2/3 lista, 1/3 panel) y mueve el botón de alta al `AppBar`.
- **Panel analítico:**
  - `SubjectSummaryCard`: Gráfica de pastel dibujada con `CustomPainter` (`_ActivityPiePainter`) comparando materias **Con actividad** (tienen al menos una tarea o bloque de horario) vs **Sin actividad**.
  - `SubjectActivityBarChartCard`: Gráfica de barras horizontales desplazable con el total de actividades (tareas + clases) por materia.
  - `SubjectEncouragementCard`: Mensaje de estado según porcentaje de vinculación.
- **Flujo de datos:** `SubjectScreen` $\rightarrow$ `SubjectController` $\rightarrow$ `notifyListeners()` $\rightarrow$ actualización de los módulos dependientes (`Schedules`, `Tasks`, `Notes`) y persistencia automática en `BackupStorageService`.

### 3.6. Respaldo, Compartir como Mensaje y Recordatorios (`lib/core/services/`)
- **Exportación e importación (`BackupStorageService`):**
  - Exporta `sked_task_respaldo_YYYY-MM-DD.json` usando `FilePicker.saveFile` (en móvil permite elegir Google Drive / iCloud Drive / almacenamiento local) o mediante `SharePlus` en móvil (`viaShareSheet: true`).
  - Importa mediante `pickAndValidateBackup` + `parseBackup`: verifica JSON válido, `app == 'sked_task'`, `version <= 1` y parseo íntegro de cada lista. Solo tras confirmación del usuario (mostrando fecha y conteos) ejecuta `applyBackup`.
- **Compartir resumen (`ShareSummaryService`):**
  - Genera texto estructurado con formato `*negrita*` y `_cursiva_` compatible con WhatsApp/Telegram, permitiendo elegir cualquier combinación de: `Materias`, `Horario semanal`, `Tareas pendientes` (con indicador de vencimiento) y `Notas importantes` (convertidas con `noteToPlainText`).
  - Ofrece vista previa editable/seleccionable, copia al portapapeles o envío mediante `SharePlus`.
- **Recordatorios locales (`ReminderService`):**
  - Disponible en Android e iOS (`ReminderService.isSupported`).
  - Programa avisos para los próximos **14 días** a la hora configurada (por defecto `18:00`) con el resumen del día siguiente (`buildReminderContent`): hasta 3 títulos de tareas pendientes y la hora/materia de la primera clase. Si al día siguiente no hay tareas pendientes ni clases, **no programa notificación** para ese día.
  - Utiliza `AndroidScheduleMode.inexactAllowWhileIdle` (evita solicitar permiso de alarmas exactas) y crea 3 canales Android separados (`sked_task_recordatorios_sound`, `_vibrate`, `_silent`).
  - Se reprograma automáticamente con un *debounce* de 800 ms cuando cambian `TaskController` o `ScheduleController`.

### 3.7. Sistema de Temas (`lib/core/theme/`)
- **8 paletas configurables (`AppTheme.palettes`):** Azul (`#2F6FED`), Índigo (`#5B5BD6`), Turquesa (`#0E9384`), Verde (`#3B8F4A`), Ámbar (`#D08700`), Coral (`#E0583A`), Rosa (`#D6458B`) y Lavanda (`#8A5CD6`).
- **Estética de modo claro:** Aplica un tintado sutil del color semilla (`2%`–`6%`) sobre tonos base crema/cálidos (`_lightBase = #F4F2ED`) para evitar blancos puros agresivos, manteniendo los `ColorScheme` estándar en modo oscuro.

---

## 4. Modelos de Datos y Almacenamiento

### 4.1. Entidades y Esquema JSON

| Modelo | Archivo | Campos principales | Particularidades de serialización |
| :--- | :--- | :--- | :--- |
| `SubjectModel` | `subject_model.dart` | `id`, `name`, `teacher`, `color`, `icon` | `color` como `color.toARGB32()`; `icon` como `icon.codePoint` (reconstruido con `fontFamily: 'MaterialIcons'`). |
| `ScheduleModel` | `schedules_model.dart` | `id`, `subjectId`, `dayOfWeek` (1–7), `startTime`, `endTime`, `classroom`, `teacher`, `attendedCount`, `missedCount` | `startTime`/`endTime` como mapas `{'hour': int, 'minute': int}`; `subjectId` guarda el **nombre** de la materia. |
| `TasksModel` | `tasks_model.dart` | `id`, `title`, `description`, `dueDate`, `isCompleted`, `subjectId`, `repeatOption` | `dueDate` en ISO-8601; `repeatOption` por `.name` (`none`, `daily`, `weekly`, `monthly`); `subjectId` guarda el **nombre** de la materia. |
| `NoteFolderModel` | `note_model.dart` | `id`, `name`, `subjectId`, `createdAt` | `createdAt` en ISO-8601; `subjectId` guarda el **id** real de `SubjectModel`. |
| `NoteModel` | `note_model.dart` | `id`, `title`, `content`, `subjectId`, `folderId` (nullable), `isPinned`, `createdAt`, `updatedAt` | `subjectId` guarda el **id** real de `SubjectModel`; `content` guarda texto plano con marcas enriquecidas. |
| `BackupData` | `backup_storage_service.dart` | `subjects`, `schedules`, `tasks`, `folders`, `notes`, `exportedAt` | Contenedor inmutable devuelto por `parseBackup` para vista previa y restauración atómica. |

### 4.2. Claves en `SharedPreferences` y Estructura de Respaldo

- **Datos académicos (gestionados por `BackupStorageService`):**
  - `sked_task_subjects` $\rightarrow$ Lista JSON de `SubjectModel`
  - `sked_task_schedules` $\rightarrow$ Lista JSON de `ScheduleModel`
  - `sked_task_tasks` $\rightarrow$ Lista JSON de `TasksModel`
  - `sked_task_note_folders` $\rightarrow$ Lista JSON de `NoteFolderModel`
  - `sked_task_notes` $\rightarrow$ Lista JSON de `NoteModel`
- **Preferencias de dispositivo (no incluidas en respaldo ni borradas al reiniciar ciclo):**
  - `sked_task_theme_mode`, `sked_task_palette` (`ThemeController`)
  - `sked_task_reminder_enabled`, `sked_task_reminder_hour`, `sked_task_reminder_minute`, `sked_task_reminder_tone` (`ReminderService`)

**Formato del archivo de respaldo (`.json`, versión 1):**
```json
{
  "app": "sked_task",
  "version": 1,
  "exportedAt": "2026-12-01T10:00:00.000",
  "subjects": [],
  "schedules": [],
  "tasks": [],
  "noteFolders": [],
  "notes": []
}
```

### 4.3. Diagrama de Relaciones y Flujo de Persistencia

```mermaid
flowchart LR
    subgraph UI["Vistas (Screens & Forms)"]
        SView["SubjectScreen"]
        ScView["ScheduleScreen"]
        TView["TasksScreen"]
        NView["NotesScreen"]
        SetView["SettingsScreen"]
    end

    subgraph CTRL["Controladores (ChangeNotifier)"]
        SC["SubjectController"]
        ScC["ScheduleController"]
        TC["TaskController"]
        NC["NoteController"]
    end

    subgraph CORE["Servicios Core"]
        BSS["BackupStorageService"]
        RS["ReminderService"]
        SP["SharedPreferences"]
        JSON["Archivo .json (Drive/Local)"]
    end

    SView --> SC
    ScView --> ScC
    TView --> TC
    NView --> NC

    SC & ScC & TC & NC -- "notifyListeners()" --> BSS
    BSS -- "Auto-guardado JSON" --> SP
    SetView -- "Export / Import" --> BSS
    BSS <--> JSON

    ScC & TC -- "notifyListeners() (debounce 800ms)" --> RS
    RS -- "zonedSchedule (Android/iOS)" --> Notif["Notificaciones Locales"]
```

---

## 5. Estado Actual y Observaciones Técnicas

### 5.1. Partes Completas y Cobertura de Pruebas
- **Funcionalidad núcleo operativa:** Los 4 módulos principales (`Horarios`, `Tareas`, `Notas`, `Materias`), la personalización de temas, los recordatorios locales, la generación de resúmenes para compartir y la exportación/importación JSON están completamente implementados y conectados en `main.dart`.
- **Pruebas unitarias activas en `test/`:**
  - `test/backup_parse_test.dart`: Verifica parsing válido, JSON corrupto, archivos de otra app y validación por registro incompleto.
  - `test/note_rich_text_test.dart`: Verifica `noteToPlainText`, formato inline/multilínea, listas con viñetas y continuación automática con `Enter`.
  - `test/reminder_content_test.dart`: Verifica `buildReminderContent` (días vacíos, tareas pendientes + primera clase, y resumen de >3 tareas).
- **Prueba obsoleta:** `test/widget_test.dart` sigue siendo la plantilla por defecto del contador (`Icons.add`, `'0'`, `'1'`), la cual no corresponde a la interfaz actual de `MyApp`.

### 5.2. Archivos Vacíos, Pendientes o No Conectados
Durante la inspección se identificaron los siguientes archivos y directorios vacíos (placeholders sin código):
- `lib/features/tasks/tasks_view.dart` (0 bytes; la vista activa está en `lib/features/tasks/views/tasks_screen.dart`).
- `lib/features/notes/notes_controller.dart`, `notes_model.dart`, `notes_view.dart` (0 bytes; el código activo usa singular: `note_controller.dart`, `note_model.dart`, `views/notes_screen.dart`).
- `lib/features/notes/views/notes_detail_screen.dart` (0 bytes; la edición/lectura se realiza directamente en `NoteFormScreen`).
- `lib/features/sync_backup/sync_controller.dart` (0 bytes; toda la lógica de respaldo reside en `lib/core/services/backup_storage_service.dart`).
- `assets/` (carpeta vacía; la sección `assets:` en `pubspec.yaml` está comentada).

### 5.3. Observaciones Técnicas y Oportunidades de Mejora

1. **Inconsistencia en las referencias a materias (`subjectId`) — Impacto Alto:**
   - `NoteModel` y `NoteFolderModel` almacenan en `subjectId` el **ID único** de `SubjectModel` (`s.id`).
   - En cambio, `TasksModel` y `ScheduleModel` almacenan en `subjectId` el **nombre** de la materia (`s.name`).
   - **Consecuencia:** Si el usuario edita y cambia el nombre de una materia en `SubjectScreen`, las tareas, horarios y gráficas de actividad vinculados a ese nombre dejan de coincidir con la materia renombrada. Además, si existen dos materias con el mismo nombre, no hay unicidad garantizada.
   - **Mejora sugerida:** Migrar `TasksModel.subjectId` y `ScheduleModel.subjectId` al `SubjectModel.id` (manteniendo compatibilidad de lectura en `fromJson` o un paso de migración en `BackupStorageService` para respaldos versión 1).

2. **Eliminación de materia sin cascada ni aviso de huérfanos:**
   - `SubjectController.deleteSubject(id)` elimina únicamente la materia; sus tareas, bloques de horario, carpetas y notas permanecen en el estado con referencias rotas o sin ícono/color asociado. En `NotesScreen`, si se elimina la última materia, las notas existentes dejan de ser navegables porque `_buildBrowseView` muestra `"Sin materias aún"` cuando `subjects.isEmpty`.
   - **Mejora sugerida:** Informar en el diálogo de confirmación cuántos elementos vinculados tiene la materia y ofrecer reasignarlos o eliminarlos en cascada.

3. **Efectos secundarios de `notifyListeners()` en filtros de UI (`TaskController`) — Impacto Medio:**
   - `TaskController` mezcla estado persistente (`_tasks`) con estado efímero de filtros (`_currentFilter`, `_selectedSubjectId`, `_dateFilterOption`, `_customSelectedDate`).
   - Como `BackupStorageService` y `ReminderService` escuchan cualquier `notifyListeners()` del controlador, cambiar un filtro en `TasksScreen` dispara una re-serialización completa de todas las tareas en `SharedPreferences` y reinicia el temporizador de 800 ms de `ReminderService.reschedule()`.
   - **Mejora sugerida:** Separar los filtros en un `ValueNotifier` o estado local de vista, o exponer eventos específicos de cambio de datos.

4. **Acoplamiento y tamaño de `lib/main.dart` (1,413 líneas):**
   - `lib/main.dart` contiene el arranque (`MyApp`), navegación (`MainNavigationScreen`), y toda la implementación de `SettingsScreen` junto con sus hojas modales y `_PaletteSwatch`.
   - **Mejora sugerida:** Extraer `SettingsScreen` y sus subcomponentes a un módulo propio (p. ej. `lib/features/settings/`).

5. **Consistencia menor de UX y código duplicado:**
   - **Diálogo de "Nueva Materia Rápida":** Está implementado de forma casi idéntica en `ScheduleFormSheet` (`schedules_form_screen.dart`) y `TasksFormScreen` (`tasks_form_screen.dart`). Podría extraerse a un widget compartido en `lib/core/widgets/`.
   - **Sistema de mensajes al usuario:** `SettingsScreen` y `BackupStorageService` utilizan `toastification`, mientras que los formularios de materias, horarios, tareas y notas usan `ScaffoldMessenger.of(context).showSnackBar(...)`. Unificar en un helper común mejoraría la consistencia visual.
   - **Rango de fechas inconsistente en creación de tareas:** En `SubjectScreen._showAddTaskForSubjectDialog` el `showDatePicker` restringe `firstDate: DateTime.now()`, impidiendo registrar tareas con fecha anterior/vencida, mientras que `TasksFormScreen` permite desde `DateTime(2020)` hasta `DateTime(2030)`.
   - **Mutabilidad de getters:** `SubjectController.subjects` y `TaskController.tasks` devuelven la lista interna directamente (a diferencia de `ScheduleController` y `NoteController` que usan `List.unmodifiable`). Conviene unificar con `List.unmodifiable`.
   - **Dependencia de `GoogleFonts`:** En entornos completamente sin internet al primer arranque, si no se incluyen archivos de fuente en `assets/`, `google_fonts` podría caer a la fuente del sistema hasta cachear la descarga. Si se desea 100% fidelidad tipográfica offline, conviene empaquetar `PlusJakartaSans` en `assets/fonts/`.
