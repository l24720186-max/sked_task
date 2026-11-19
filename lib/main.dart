import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:toastification/toastification.dart';

import 'core/services/backup_storage_service.dart';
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
  ThemeMode _themeMode = ThemeMode.system;

  void _setThemeMode(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      child: MaterialApp(
        title: 'Sked & Task',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          textTheme: GoogleFonts.plusJakartaSansTextTheme(),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
          textTheme: GoogleFonts.plusJakartaSansTextTheme(
            ThemeData(brightness: Brightness.dark).textTheme,
          ),
        ),
        themeMode: _themeMode,
        home: MainNavigationScreen(
          themeMode: _themeMode,
          onThemeChanged: _setThemeMode,
        ),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;

  const MainNavigationScreen({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
  });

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

    // Carga automática de datos locales persistentes
    _backupStorageService.loadAllLocally();
  }

  @override
  void dispose() {
    _backupStorageService.detachControllers();
    _subjectController.dispose();
    _taskController.dispose();
    _scheduleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      TasksScreen(
        subjectController: _subjectController,
        taskController: _taskController,
      ),
      SubjectScreen(
        controller: _subjectController,
        taskController: _taskController,
        scheduleController: _scheduleController,
      ),
      ScheduleScreen(
        subjectController: _subjectController,
        scheduleController: _scheduleController,
      ),
      NotesScreen(
        noteController: _noteController,
        subjectController: _subjectController,
      ),
      SettingsScreen(
        currentThemeMode: widget.themeMode,
        onThemeChanged: widget.onThemeChanged,
        subjectController: _subjectController,
        scheduleController: _scheduleController,
        taskController: _taskController,
        noteController: _noteController,
        backupStorageService: _backupStorageService,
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
            icon: Icon(Icons.task_alt_outlined),
            selectedIcon: Icon(Icons.task_alt_rounded),
            label: 'Tareas',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            selectedIcon: Icon(Icons.book_rounded),
            label: 'Materias',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Horarios',
          ),
          NavigationDestination(
            icon: Icon(Icons.sticky_note_2_outlined),
            selectedIcon: Icon(Icons.sticky_note_2_rounded),
            label: 'Notas',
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
  final ThemeMode currentThemeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final SubjectController subjectController;
  final ScheduleController scheduleController;
  final TaskController taskController;
  final NoteController noteController;
  final BackupStorageService backupStorageService;

  const SettingsScreen({
    super.key,
    required this.currentThemeMode,
    required this.onThemeChanged,
    required this.subjectController,
    required this.scheduleController,
    required this.taskController,
    required this.noteController,
    required this.backupStorageService,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Seleccionar Tema'),
          content: RadioGroup<ThemeMode>(
            groupValue: widget.currentThemeMode,
            onChanged: (mode) {
              if (mode != null) {
                HapticFeedback.selectionClick();
                widget.onThemeChanged(mode);
                Navigator.pop(dialogContext);
              }
            },
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<ThemeMode>(
                  title: Text('Sistema'),
                  value: ThemeMode.system,
                ),
                RadioListTile<ThemeMode>(
                  title: Text('Claro'),
                  value: ThemeMode.light,
                ),
                RadioListTile<ThemeMode>(
                  title: Text('Oscuro'),
                  value: ThemeMode.dark,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showStorageManagerSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final colorScheme = Theme.of(sheetContext).colorScheme;

        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            top: 16,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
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
              final schedulesCount = widget.scheduleController.schedules.length;
              final tasksCount = widget.taskController.tasks.length;
              final notesCount = widget.noteController.notes.length;

              return Column(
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
                        color: colorScheme.outlineVariant.withValues(alpha: 0.6),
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
                          color: colorScheme.primaryContainer.withValues(alpha: 0.5),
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
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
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
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                      ),
                    ),
                    color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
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

                  // Opción 1: Exportar Respaldo
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                      ),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                        child: Icon(Icons.upload_file_rounded, color: colorScheme.primary),
                      ),
                      title: const Text(
                        'Exportar respaldo (.json)',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                      ),
                      subtitle: const Text(
                        'Genera una copia completa de tus materias, tareas, horarios y notas',
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () async {
                        HapticFeedback.lightImpact();
                        await widget.backupStorageService.exportBackup(context);
                      },
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Opción 2: Importar Respaldo
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                      ),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.teal.withValues(alpha: 0.12),
                        child: const Icon(Icons.download_rounded, color: Colors.teal),
                      ),
                      title: const Text(
                        'Importar respaldo (.json)',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                      ),
                      subtitle: const Text(
                        'Restaura tus datos desde un archivo .json generado previamente',
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        _confirmImportBackup(context);
                      },
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Opción 3: Reiniciar Ciclo Escolar / Eliminar todo
                  Card(
                    elevation: 0,
                    color: colorScheme.errorContainer.withValues(alpha: 0.25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: colorScheme.error.withValues(alpha: 0.35),
                      ),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: colorScheme.error.withValues(alpha: 0.15),
                        child: Icon(Icons.delete_forever_rounded, color: colorScheme.error),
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
                      trailing: Icon(Icons.chevron_right_rounded, color: colorScheme.error),
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        _confirmClearAllCycle(context);
                      },
                    ),
                  ),
                ],
              );
            },
          ),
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
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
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

  void _confirmImportBackup(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Restaurar Respaldo'),
        content: const Text(
          'Al importar un archivo de respaldo, se reemplazarán los datos actuales con los contenidos en dicho archivo.\n\n¿Deseas continuar y seleccionar el archivo .json?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancelar'),
          ),
          FilledButton.icon(
            onPressed: () async {
              Navigator.pop(dialogCtx);
              await widget.backupStorageService.importBackup(parentContext);
            },
            icon: const Icon(Icons.folder_open_rounded),
            label: const Text('Seleccionar archivo'),
          ),
        ],
      ),
    );
  }

  void _confirmClearAllCycle(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (firstDialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                  description: const Text('Se han eliminado todos los registros locales.'),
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

  String _getThemeLabel(ThemeMode mode) {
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
            elevation: 0.5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant
                    .withValues(alpha: 0.3),
              ),
            ),
            child: ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Tema visual'),
              subtitle: Text(
                'Actual: ${_getThemeLabel(widget.currentThemeMode)}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                HapticFeedback.lightImpact();
                _showThemeDialog();
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0.5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant
                    .withValues(alpha: 0.3),
              ),
            ),
            child: SwitchListTile(
              secondary: const Icon(Icons.notifications_active_outlined),
              title: const Text('Notificaciones'),
              subtitle: Text(
                _notificationsEnabled ? 'Activadas' : 'Desactivadas',
              ),
              value: _notificationsEnabled,
              onChanged: (bool value) {
                HapticFeedback.selectionClick();
                setState(() {
                  _notificationsEnabled = value;
                });
                toastification.show(
                  context: context,
                  type: value ? ToastificationType.success : ToastificationType.info,
                  style: ToastificationStyle.flat,
                  title: Text(
                    value
                        ? 'Notificaciones activadas'
                        : 'Notificaciones desactivadas',
                  ),
                  autoCloseDuration: const Duration(seconds: 2),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0.5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant
                    .withValues(alpha: 0.3),
              ),
            ),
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
