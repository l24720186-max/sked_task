import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:toastification/toastification.dart';

import 'core/services/backup_storage_service.dart';
import 'core/services/opened_file_service.dart';
import 'core/services/reminder_service.dart';
import 'core/services/share_summary_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/widgets/restore_backup_dialog.dart';
import 'core/widgets/splash_overlay.dart';
import 'features/notes/note_controller.dart';
import 'features/notes/views/notes_screen.dart';
import 'features/schedules/schedules_controller.dart';
import 'features/schedules/views/schedules_screen.dart';
import 'features/subjects/subject_controller.dart';
import 'features/subjects/views/subject_screen.dart';
import 'features/tasks/tasks_controller.dart';
import 'features/tasks/views/tasks_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ThemeController _themeController = ThemeController();

  @override
  void initState() {
    super.initState();
    _themeController.load();
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeController,
      builder: (context, _) {
        final palette = _themeController.palette;
        return ToastificationWrapper(
          child: MaterialApp(
            title: 'Sked & Task',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(palette, Brightness.light),
            darkTheme: AppTheme.build(palette, Brightness.dark),
            themeMode: _themeController.themeMode,
            home: _AppShell(themeController: _themeController),
          ),
        );
      },
    );
  }
}

/// Muestra la animación de entrada encima de la pantalla principal mientras
/// esta carga los datos locales por debajo.
class _AppShell extends StatefulWidget {
  final ThemeController themeController;

  const _AppShell({required this.themeController});

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MainNavigationScreen(themeController: widget.themeController),
        if (_showSplash)
          Positioned.fill(
            child: SplashOverlay(
              onFinished: () => setState(() => _showSplash = false),
            ),
          ),
      ],
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final ThemeController themeController;

  const MainNavigationScreen({super.key, required this.themeController});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  late final SubjectController _subjectController;
  late final TaskController _taskController;
  late final ScheduleController _scheduleController;
  late final NoteController _noteController;
  late final BackupStorageService _backupStorageService;
  late final ReminderService _reminderService;
  final OpenedFileService _openedFileService = OpenedFileService();

  @override
  void initState() {
    super.initState();
    _subjectController = SubjectController();
    _taskController = TaskController();
    _scheduleController = ScheduleController();
    _noteController = NoteController();

    _backupStorageService = BackupStorageService();
    _backupStorageService.attachControllers(
      subjectController: _subjectController,
      scheduleController: _scheduleController,
      taskController: _taskController,
      noteController: _noteController,
    );

    _reminderService = ReminderService(
      taskController: _taskController,
      scheduleController: _scheduleController,
    );

    // Carga automática de datos locales persistentes; después se programan
    // los recordatorios con los datos ya cargados.
    _backupStorageService.loadAllLocally().then((_) {
      if (!mounted) return;
      _reminderService.init();
      // Después de la carga: si no, los datos guardados pisarían los del
      // respaldo que se acaba de abrir.
      _openedFileService.start(
        onFile: _restoreOpenedFile,
        onError: _showOpenedFileError,
      );
    });
  }

  Future<void> _restoreOpenedFile(String content) async {
    if (!mounted) return;
    final BackupData data;
    try {
      data = BackupStorageService.parseBackup(content);
    } on FormatException catch (e) {
      _showOpenedFileError(e.message);
      return;
    }
    await confirmAndRestoreBackup(context, _backupStorageService, data);
  }

  void _showOpenedFileError(String message) {
    if (!mounted) return;
    toastification.show(
      context: context,
      type: ToastificationType.error,
      style: ToastificationStyle.flat,
      title: const Text('No se pudo abrir el archivo'),
      description: Text(message),
      autoCloseDuration: const Duration(seconds: 5),
    );
  }

  @override
  void dispose() {
    _openedFileService.dispose();
    _backupStorageService.detachControllers();
    _reminderService.dispose();
    _subjectController.dispose();
    _taskController.dispose();
    _scheduleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      ScheduleScreen(
        subjectController: _subjectController,
        scheduleController: _scheduleController,
      ),
      TasksScreen(
        subjectController: _subjectController,
        taskController: _taskController,
      ),
      NotesScreen(
        noteController: _noteController,
        subjectController: _subjectController,
      ),
      SubjectScreen(
        controller: _subjectController,
        taskController: _taskController,
        scheduleController: _scheduleController,
      ),
      SettingsScreen(
        themeController: widget.themeController,
        subjectController: _subjectController,
        scheduleController: _scheduleController,
        taskController: _taskController,
        noteController: _noteController,
        backupStorageService: _backupStorageService,
        reminderService: _reminderService,
      ),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeIn,
        switchOutCurve: Curves.easeOut,
        child: KeyedSubtree(
          key: ValueKey<int>(_selectedIndex),
          child: screens[_selectedIndex],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          HapticFeedback.selectionClick();
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Horarios',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_alt_outlined),
            selectedIcon: Icon(Icons.task_alt_rounded),
            label: 'Tareas',
          ),
          NavigationDestination(
            icon: Icon(Icons.sticky_note_2_outlined),
            selectedIcon: Icon(Icons.sticky_note_2_rounded),
            label: 'Notas',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            selectedIcon: Icon(Icons.book_rounded),
            label: 'Materias',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final ThemeController themeController;
  final SubjectController subjectController;
  final ScheduleController scheduleController;
  final TaskController taskController;
  final NoteController noteController;
  final BackupStorageService backupStorageService;
  final ReminderService reminderService;

  const SettingsScreen({
    super.key,
    required this.themeController,
    required this.subjectController,
    required this.scheduleController,
    required this.taskController,
    required this.noteController,
    required this.backupStorageService,
    required this.reminderService,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _formatReminderTime(TimeOfDay t) {
    final hour12 = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final period = t.period == DayPeriod.am ? 'a. m.' : 'p. m.';
    return '$hour12:${t.minute.toString().padLeft(2, '0')} $period';
  }

  void _showToast(String title, {String? description, bool error = false}) {
    if (!mounted) return;
    toastification.show(
      context: context,
      type: error ? ToastificationType.warning : ToastificationType.success,
      style: ToastificationStyle.flat,
      title: Text(title),
      description: description != null ? Text(description) : null,
      autoCloseDuration: const Duration(seconds: 4),
    );
  }

  void _showRemindersSheet() {
    final reminders = widget.reminderService;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: reminders,
          builder: (context, _) {
            final colorScheme = Theme.of(context).colorScheme;
            final enabled = reminders.enabled;

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Recordatorios',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Un aviso la tarde anterior con las tareas por entregar y las clases del día siguiente. Solo se envía si ese día tienes algo.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      color: enabled
                          ? colorScheme.primaryContainer.withValues(alpha: 0.5)
                          : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                      child: SwitchListTile(
                        secondary: Icon(
                          enabled
                              ? Icons.notifications_active_rounded
                              : Icons.notifications_none_rounded,
                          color: enabled ? colorScheme.primary : null,
                        ),
                        title: const Text(
                          'Recordatorio del día anterior',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        value: enabled,
                        onChanged: (value) async {
                          HapticFeedback.selectionClick();
                          final ok = await reminders.setEnabled(value);
                          if (!ok) {
                            _showToast(
                              'Permiso de notificaciones denegado',
                              description: 'Actívalo en los ajustes del sistema para recibir recordatorios.',
                              error: true,
                            );
                          } else if (value) {
                            _showToast(
                              'Recordatorios activados',
                              description:
                                  'Te avisaremos a las ${_formatReminderTime(reminders.time)}.',
                            );
                          }
                        },
                      ),
                    ),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: enabled ? 1 : 0.45,
                      child: IgnorePointer(
                        ignoring: !enabled,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 18),
                            Text(
                              'HORA DEL AVISO',
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.schedule_rounded),
                              title: Text(
                                _formatReminderTime(reminders.time),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: const Text('Del día anterior'),
                              trailing: const Icon(Icons.edit_rounded),
                              onTap: () async {
                                HapticFeedback.lightImpact();
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: reminders.time,
                                  helpText: 'Hora del recordatorio',
                                );
                                if (picked != null) {
                                  await reminders.setTime(picked);
                                }
                              },
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'TONO',
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            RadioGroup<ReminderTone>(
                              groupValue: reminders.tone,
                              onChanged: (tone) {
                                if (tone == null) return;
                                HapticFeedback.selectionClick();
                                reminders.setTone(tone);
                              },
                              child: Column(
                                children: ReminderTone.values
                                    .map(
                                      (tone) => RadioListTile<ReminderTone>(
                                        contentPadding: EdgeInsets.zero,
                                        value: tone,
                                        secondary: Icon(tone.icon),
                                        title: Text(tone.label),
                                        subtitle: Text(
                                          tone.description,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () async {
                                HapticFeedback.lightImpact();
                                final ok = await reminders.sendTest();
                                if (!ok) {
                                  _showToast(
                                    'No se pudo enviar la prueba',
                                    description:
                                        'Revisa el permiso de notificaciones.',
                                    error: true,
                                  );
                                }
                              },
                              icon: const Icon(Icons.notification_add_rounded),
                              label: const Text(
                                'Enviar notificación de prueba',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showThemeSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: widget.themeController,
          builder: (context, _) {
            final controller = widget.themeController;
            final colorScheme = Theme.of(context).colorScheme;

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Tema visual',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'MODO',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded),
                          label: Text('Sistema'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded),
                          label: Text('Claro'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded),
                          label: Text('Oscuro'),
                        ),
                      ],
                      selected: {controller.themeMode},
                      showSelectedIcon: false,
                      onSelectionChanged: (sel) {
                        HapticFeedback.selectionClick();
                        controller.setThemeMode(sel.first);
                      },
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'COLOR DE ACENTO',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Cada color tiene versión clara y oscura.',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 14,
                      children: AppTheme.palettes.map((palette) {
                        final selected = palette.id == controller.palette.id;
                        return _PaletteSwatch(
                          palette: palette,
                          selected: selected,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            controller.setPalette(palette);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showStorageManagerSheet() {
    final hostContext = context;
    String? activeAction;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final colorScheme = Theme.of(sheetContext).colorScheme;

        return StatefulBuilder(
          builder: (sheetStateContext, setSheetState) {
            final isBusy = activeAction != null;

            Future<void> runBackupAction(
              String actionId,
              Future<void> Function() task,
            ) async {
              if (isBusy) return;
              setSheetState(() => activeAction = actionId);
              try {
                await task();
              } finally {
                if (sheetStateContext.mounted) {
                  setSheetState(() => activeAction = null);
                }
              }
            }

            return Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              padding: EdgeInsets.only(
                top: 16,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetContext).size.height * 0.9,
              ),
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  widget.subjectController,
                  widget.scheduleController,
                  widget.taskController,
                  widget.noteController,
                ]),
                builder: (context, _) {
                  final subjectsCount = widget.subjectController.subjects.length;
                  final schedulesCount =
                      widget.scheduleController.schedules.length;
                  final tasksCount = widget.taskController.tasks.length;
                  final notesCount = widget.noteController.notes.length;

                  return SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Tirador superior
                        Center(
                          child: Container(
                            width: 44,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: colorScheme.outlineVariant.withValues(
                                alpha: 0.6,
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),

                        // Título
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer.withValues(
                                  alpha: 0.5,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.storage_rounded,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Datos y Almacenamiento',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    'Gestión local, respaldos y ciclo escolar',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => Navigator.pop(sheetContext),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Resumen de registros guardados
                        Card(
                          color: colorScheme.surfaceContainerHighest.withValues(
                            alpha: 0.35,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'REGISTROS ACTUALES EN EL DISPOSITIVO',
                                  style: TextStyle(
                                    fontSize: 11,
                                    letterSpacing: 0.8,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    _metricBadge(
                                      context,
                                      icon: Icons.book_rounded,
                                      label: 'Materias',
                                      count: subjectsCount,
                                      color: Colors.blue,
                                    ),
                                    _metricBadge(
                                      context,
                                      icon: Icons.calendar_month_rounded,
                                      label: 'Clases',
                                      count: schedulesCount,
                                      color: Colors.teal,
                                    ),
                                    _metricBadge(
                                      context,
                                      icon: Icons.task_alt_rounded,
                                      label: 'Tareas',
                                      count: tasksCount,
                                      color: Colors.orange,
                                    ),
                                    _metricBadge(
                                      context,
                                      icon: Icons.sticky_note_2_rounded,
                                      label: 'Notas',
                                      count: notesCount,
                                      color: Colors.purple,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        _storageSectionLabel(context, 'RESPALDO (.JSON)'),
                        Builder(
                          builder: (tileContext) => _storageTile(
                            tileContext,
                            icon: Icons.save_alt_rounded,
                            color: colorScheme.primary,
                            title: 'Exportar respaldo (.json)',
                            subtitle: _isMobile
                                ? 'Guárdalo en una carpeta de tu celular, como Descargas'
                                : 'Guarda una copia completa de materias, tareas, horarios y notas',
                            enabled: !isBusy,
                            isLoading: activeAction == 'export',
                            onTap: () => runBackupAction('export', () async {
                              HapticFeedback.lightImpact();
                              await widget.backupStorageService.exportBackup(
                                tileContext,
                                feedbackContext: hostContext,
                              );
                            }),
                          ),
                        ),
                        if (_isMobile)
                          Builder(
                            builder: (tileContext) => _storageTile(
                              tileContext,
                              icon: Icons.send_rounded,
                              color: Colors.indigo,
                              title: 'Enviar archivo de respaldo',
                              subtitle:
                                  'Guárdalo en Drive o envíalo por correo, WhatsApp u otra app',
                              enabled: !isBusy,
                              isLoading: activeAction == 'share',
                              onTap: () => runBackupAction('share', () async {
                                HapticFeedback.lightImpact();
                                await widget.backupStorageService.exportBackup(
                                  tileContext,
                                  feedbackContext: hostContext,
                                  viaShareSheet: true,
                                );
                              }),
                            ),
                          ),
                        _storageTile(
                          context,
                          icon: Icons.cloud_download_rounded,
                          color: Colors.teal,
                          title: 'Importar respaldo (.json)',
                          subtitle:
                              'Desde Drive, iCloud o el dispositivo. Se valida antes de reemplazar tus datos',
                          enabled: !isBusy,
                          isLoading: activeAction == 'import',
                          onTap: () => runBackupAction('import', _startImport),
                        ),
                        const SizedBox(height: 10),
                        _storageSectionLabel(context, 'COMPARTIR'),
                        _storageTile(
                          context,
                          icon: Icons.forum_rounded,
                          color: const Color(0xFF25A366),
                          title: 'Compartir como mensaje',
                          subtitle:
                              'Envía tu horario, tareas o notas como texto por WhatsApp u otras apps',
                          enabled: !isBusy,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            _showShareMessageSheet();
                          },
                        ),
                        const SizedBox(height: 14),

                        // Opción 3: Reiniciar Ciclo Escolar / Eliminar todo
                        Card(
                          elevation: 0,
                          color: colorScheme.errorContainer.withValues(
                            alpha: 0.25,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: colorScheme.error.withValues(alpha: 0.35),
                            ),
                          ),
                          child: ListTile(
                            enabled: !isBusy,
                            leading: CircleAvatar(
                              backgroundColor: colorScheme.error.withValues(
                                alpha: 0.15,
                              ),
                              child: Icon(
                                Icons.delete_forever_rounded,
                                color: colorScheme.error,
                              ),
                            ),
                            title: Text(
                              'Reiniciar ciclo / Eliminar todo',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.error,
                                fontSize: 14.5,
                              ),
                            ),
                            subtitle: Text(
                              'Borra permanentemente todos los datos guardados en este dispositivo',
                              style: TextStyle(
                                fontSize: 12,
                                color: colorScheme.onErrorContainer,
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              color: colorScheme.error,
                            ),
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              _confirmClearAllCycle(context);
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _metricBadge(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int count,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(height: 4),
        Text(
          '$count',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  bool get _isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Widget _storageSectionLabel(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 0.8,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _storageTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool enabled = true,
    bool isLoading = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          enabled: enabled,
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
          ),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
          trailing: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.chevron_right_rounded),
          onTap: enabled ? onTap : null,
        ),
      ),
    );
  }

  /// Selecciona el archivo, lo valida por completo y solo entonces pide
  /// confirmación mostrando lo que contiene. Los datos actuales no se tocan
  /// si el archivo está dañado o si el usuario cancela.
  Future<void> _startImport() async {
    HapticFeedback.lightImpact();
    final data = await widget.backupStorageService.pickAndValidateBackup(
      context,
      feedbackContext: context,
    );
    if (data == null || !mounted) return;

    await confirmAndRestoreBackup(context, widget.backupStorageService, data);
  }

  void _showShareMessageSheet() {
    final service = ShareSummaryService(
      subjectController: widget.subjectController,
      scheduleController: widget.scheduleController,
      taskController: widget.taskController,
      noteController: widget.noteController,
    );
    final selected = <ShareSection>{
      ShareSection.schedule,
      ShareSection.pendingTasks,
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final colorScheme = Theme.of(context).colorScheme;
            final text = service.buildSummary(selected);

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Compartir como mensaje',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Elige qué incluir. El texto usa el formato de WhatsApp.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ShareSection.values.map((section) {
                          return FilterChip(
                            avatar: Icon(section.icon, size: 18),
                            label: Text(section.label),
                            selected: selected.contains(section),
                            onSelected: (value) {
                              HapticFeedback.selectionClick();
                              setSheetState(() {
                                if (value) {
                                  selected.add(section);
                                } else {
                                  selected.remove(section);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 240),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest.withValues(
                            alpha: 0.5,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(12),
                          child: SelectableText(
                            text,
                            style: const TextStyle(fontSize: 12.5, height: 1.4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: selected.isEmpty
                                  ? null
                                  : () async {
                                      HapticFeedback.lightImpact();
                                      await Clipboard.setData(
                                        ClipboardData(text: text),
                                      );
                                      if (context.mounted) {
                                        toastification.show(
                                          context: context,
                                          type: ToastificationType.success,
                                          style: ToastificationStyle.flat,
                                          title: const Text(
                                            'Resumen copiado al portapapeles',
                                          ),
                                          autoCloseDuration: const Duration(
                                            seconds: 2,
                                          ),
                                        );
                                      }
                                    },
                              icon: const Icon(Icons.copy_rounded),
                              label: const Text('Copiar'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Builder(
                              builder: (buttonContext) => FilledButton.icon(
                                onPressed: selected.isEmpty
                                    ? null
                                    : () {
                                        HapticFeedback.lightImpact();
                                        service.share(buttonContext, text);
                                      },
                                icon: const Icon(Icons.share_rounded),
                                label: const Text('Compartir'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmClearAllCycle(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (firstDialogCtx) => AlertDialog(
        title: const Text('¿Reiniciar ciclo escolar?'),
        content: const Text(
          'Esta acción está diseñada para cambios de semestre o ciclo escolar. Se borrarán todas las materias, horarios, asistencias, tareas y notas del dispositivo.\n\nTe recomendamos exportar un respaldo primero si deseas conservarlos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(firstDialogCtx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(firstDialogCtx);
              _secondConfirmClearAll(parentContext);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }

  void _secondConfirmClearAll(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (secondDialogCtx) => AlertDialog(
        title: const Text('Confirmación Definitiva'),
        content: const Text(
          '¿Realmente estás seguro de eliminar TODOS los datos locales?\n\nEsta operación es irreversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(secondDialogCtx),
            child: const Text('No, cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              HapticFeedback.heavyImpact();
              Navigator.pop(secondDialogCtx);
              await widget.backupStorageService.clearAllData();
              if (parentContext.mounted) {
                toastification.show(
                  context: parentContext,
                  type: ToastificationType.success,
                  style: ToastificationStyle.flat,
                  title: const Text('Ciclo escolar reiniciado'),
                  description: const Text(
                    'Se han eliminado todos los registros locales.',
                  ),
                  autoCloseDuration: const Duration(seconds: 4),
                );
              }
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sí, eliminar todo'),
          ),
        ],
      ),
    );
  }

  String _getThemeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Claro';
      case ThemeMode.dark:
        return 'Oscuro';
      case ThemeMode.system:
        return 'Sistema';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Tema visual'),
              subtitle: ListenableBuilder(
                listenable: widget.themeController,
                builder: (context, _) => Text(
                  '${widget.themeController.palette.name} · '
                  '${_getThemeModeLabel(widget.themeController.themeMode)}',
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                HapticFeedback.lightImpact();
                _showThemeSheet();
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListenableBuilder(
              listenable: widget.reminderService,
              builder: (context, _) {
                final reminders = widget.reminderService;
                final supported = ReminderService.isSupported;
                return ListTile(
                  enabled: supported,
                  leading: Icon(
                    reminders.enabled && supported
                        ? Icons.notifications_active_outlined
                        : Icons.notifications_none_outlined,
                  ),
                  title: const Text('Recordatorios'),
                  subtitle: Text(
                    !supported
                        ? 'Disponible en Android e iOS'
                        : reminders.enabled
                        ? 'Día anterior a las ${_formatReminderTime(reminders.time)} · ${reminders.tone.label}'
                        : 'Desactivados',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _showRemindersSheet();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.storage_outlined),
              title: const Text('Datos y Almacenamiento'),
              subtitle: const Text('Respaldos, importación y ciclo escolar'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                HapticFeedback.lightImpact();
                _showStorageManagerSheet();
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Muestra una paleta con su versión clara (izquierda) y oscura (derecha).
class _PaletteSwatch extends StatelessWidget {
  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  const _PaletteSwatch({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final light = AppTheme.colorSchemeFor(palette, Brightness.light);
    final dark = AppTheme.colorSchemeFor(palette, Brightness.dark);
    final current = Theme.of(context).colorScheme;

    Widget half(ColorScheme scheme) => Expanded(
      child: Container(
        color: scheme.surface,
        alignment: Alignment.center,
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: scheme.primary,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: 'Color ${palette.name}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 72,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 64,
                height: 48,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? light.primary : current.outlineVariant,
                    width: selected ? 2.5 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    children: [
                      Row(children: [half(light), half(dark)]),
                      if (selected)
                        Center(
                          child: CircleAvatar(
                            radius: 11,
                            backgroundColor: light.primary,
                            child: Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: light.onPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                palette.name,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
