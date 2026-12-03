import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sked_task/core/services/backup_storage_service.dart';
import 'package:sked_task/core/theme/app_theme.dart';
import 'package:sked_task/core/widgets/add_action_button.dart';
import 'package:sked_task/core/widgets/slidable_action_card.dart';
import 'package:sked_task/features/notes/note_controller.dart';
import 'package:sked_task/features/notes/note_model.dart';
import 'package:sked_task/features/notes/views/note_form_screen.dart';
import 'package:sked_task/features/notes/views/notes_screen.dart';
import 'package:sked_task/features/schedules/schedules_controller.dart';
import 'package:sked_task/features/schedules/schedules_model.dart';
import 'package:sked_task/features/schedules/views/schedules_form_screen.dart';
import 'package:sked_task/features/schedules/views/schedules_screen.dart';
import 'package:sked_task/features/subjects/subject_controller.dart';
import 'package:sked_task/features/subjects/subject_model.dart';
import 'package:sked_task/features/subjects/views/subject_screen.dart';
import 'package:sked_task/features/tasks/tasks_controller.dart';
import 'package:sked_task/features/tasks/tasks_model.dart';
import 'package:sked_task/features/tasks/views/tasks_form_screen.dart';
import 'package:sked_task/features/tasks/views/tasks_screen.dart';

void main() {
  // La fuente de pruebas dibuja cada letra como un cuadrado y provoca
  // desbordes que no existen en la app: se carga la fuente real.
  setUpAll(() async {
    final loader = FontLoader(AppTheme.fontFamily);
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(
        rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'),
      );
    }
    await loader.load();
  });

  ThemeData appTheme() =>
      AppTheme.build(AppTheme.palettes.first, Brightness.light);

  Widget wrapWithSize(Widget child, Size size) {
    return MediaQuery(
      data: MediaQueryData(size: size),
      child: MaterialApp(theme: appTheme(), home: child),
    );
  }

  const mobileSize = Size(390, 844);
  const desktopSize = Size(1200, 800);

  group('Diseño móvil superior y ocultación de FAB en Resumen', () {
    testWidgets('TasksScreen usa SegmentedButton superior y oculta FAB en Resumen',
        (tester) async {
      await tester.binding.setSurfaceSize(mobileSize);
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final subjectCtrl = SubjectController();
      final taskCtrl = TaskController();
      taskCtrl.addTask(
        TasksModel(
          id: 't1',
          title: 'Resolver guía',
          description: 'Cap. 3',
          dueDate: DateTime.now(),
          subjectId: 'Cálculo',
        ),
      );

      await tester.pumpWidget(
        wrapWithSize(
          TasksScreen(
            subjectController: subjectCtrl,
            taskController: taskCtrl,
          ),
          mobileSize,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExpansionTile), findsNothing);
      expect(find.text('Agregar Tarea'), findsOneWidget);
      expect(find.byType(SlidableActionCard), findsOneWidget);

      await tester.tap(find.text('Resumen'));
      await tester.pumpAndSettle();

      expect(find.text('Panel de Rendimiento'), findsOneWidget);
      expect(find.text('Agregar Tarea'), findsNothing);
    });

    testWidgets(
        'ScheduleScreen usa SegmentedButton superior, oculta FAB y permite deslizar',
        (tester) async {
      await tester.binding.setSurfaceSize(mobileSize);
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final subjectCtrl = SubjectController()
        ..addSubject(
          SubjectModel(id: 's1', name: 'Física', color: Colors.indigo),
        );
      final day = DateTime.now().weekday > 5 ? 1 : DateTime.now().weekday;
      final scheduleCtrl = ScheduleController()
        ..addSchedule(
          ScheduleModel(
            id: 'sch1',
            subjectId: 'Física',
            dayOfWeek: day,
            startTime: const TimeOfDay(hour: 8, minute: 0),
            endTime: const TimeOfDay(hour: 9, minute: 30),
            classroom: 'A-12',
            teacher: 'Prof. García',
          ),
        );

      await tester.pumpWidget(
        wrapWithSize(
          ScheduleScreen(
            subjectController: subjectCtrl,
            scheduleController: scheduleCtrl,
          ),
          mobileSize,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExpansionTile), findsNothing);
      expect(find.text('Agregar Bloque'), findsOneWidget);
      expect(find.byType(SlidableActionCard), findsOneWidget);

      // Deslizar hacia la izquierda abre acciones de eliminar.
      await tester.drag(find.byType(Slidable), const Offset(-250, 0));
      await tester.pumpAndSettle();
      expect(find.text('Eliminar'), findsOneWidget);

      await tester.tap(find.text('Resumen'));
      await tester.pumpAndSettle();

      expect(find.text('Control de Asistencia'), findsOneWidget);
      expect(find.text('Agregar Bloque'), findsNothing);
    });

    testWidgets(
        'NotesScreen usa SegmentedButton superior, oculta FABs y tiene Slidable en carpetas y notas',
        (tester) async {
      await tester.binding.setSurfaceSize(mobileSize);
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final now = DateTime.now();
      final subjectCtrl = SubjectController()
        ..addSubject(
          SubjectModel(id: 's1', name: 'Historia', color: Colors.teal),
        );
      final noteCtrl = NoteController()
        ..setFoldersAndNotes(
          folders: [
            NoteFolderModel(
              id: 'f1',
              name: 'Unidad 1',
              subjectId: 's1',
              createdAt: now,
            ),
          ],
          notes: [
            NoteModel(
              id: 'n1',
              title: 'Resumen clase',
              content: 'Contenido de prueba',
              subjectId: 's1',
              createdAt: now,
              updatedAt: now,
            ),
          ],
        );

      await tester.pumpWidget(
        wrapWithSize(
          NotesScreen(
            noteController: noteCtrl,
            subjectController: subjectCtrl,
          ),
          mobileSize,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExpansionTile), findsNothing);
      expect(find.text('Nueva Nota'), findsOneWidget);
      // En "Todas" no aparece Nueva Carpeta hasta seleccionar una materia.
      expect(find.text('Nueva Carpeta'), findsNothing);
      // 1 carpeta + 1 nota suelta = 2 tarjetas deslizables.
      expect(find.byType(SlidableActionCard), findsNWidgets(2));

      // Seleccionar materia "Historia" habilita el botón Nueva Carpeta.
      await tester.tap(find.text('Historia').first);
      await tester.pumpAndSettle();
      expect(find.text('Nueva Carpeta'), findsOneWidget);

      // Cambiar a Resumen oculta ambos FABs.
      await tester.tap(find.text('Resumen'));
      await tester.pumpAndSettle();
      expect(find.text('Resumen de Apuntes'), findsOneWidget);
      expect(find.text('Nueva Nota'), findsNothing);
      expect(find.text('Nueva Carpeta'), findsNothing);
    });

    testWidgets('SubjectScreen incluye SlidableActionCard en las materias',
        (tester) async {
      await tester.binding.setSurfaceSize(mobileSize);
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final subjectCtrl = SubjectController()
        ..addSubject(
          SubjectModel(
            id: 's1',
            name: 'Química',
            teacher: 'Dra. López',
            color: Colors.purple,
          ),
        );

      await tester.pumpWidget(
        wrapWithSize(
          SubjectScreen(controller: subjectCtrl),
          mobileSize,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SlidableActionCard), findsOneWidget);
      await tester.drag(find.byType(Slidable), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(find.text('Editar'), findsOneWidget);
    });

    testWidgets('Pantallas anchas mueven botones al AppBar sin FAB flotante',
        (tester) async {
      await tester.binding.setSurfaceSize(desktopSize);
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final subjectCtrl = SubjectController();
      final taskCtrl = TaskController();
      final scheduleCtrl = ScheduleController();

      await tester.pumpWidget(
        wrapWithSize(
          TasksScreen(
            subjectController: subjectCtrl,
            taskController: taskCtrl,
          ),
          desktopSize,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.text('Agregar Tarea'), findsOneWidget);
      expect(find.text('Panel de Rendimiento'), findsOneWidget);

      await tester.pumpWidget(
        wrapWithSize(
          ScheduleScreen(
            subjectController: subjectCtrl,
            scheduleController: scheduleCtrl,
          ),
          desktopSize,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsNothing);
      // El estado vacío repite la acción de la barra superior.
      expect(
        find.widgetWithText(AddActionBarButton, 'Agregar Bloque'),
        findsOneWidget,
      );
      expect(find.text('Control de Asistencia'), findsOneWidget);
    });
  });

  group('Tamaño de botones y adaptación a cada pantalla', () {
    final now = DateTime.now();
    late SubjectController subjects;
    late TaskController tasks;
    late ScheduleController schedules;
    late NoteController notes;

    setUp(() {
      const name = 'Programación Orientada a Objetos';
      subjects = SubjectController()
        ..addSubject(
          SubjectModel(
            id: 's1',
            name: name,
            teacher: 'Dra. López Hernández',
            color: Colors.indigo,
          ),
        );
      tasks = TaskController()
        ..addTask(
          TasksModel(
            id: 't1',
            title: 'Resolver guía',
            description: 'Capítulo 3',
            dueDate: now,
            subjectId: 'Cálculo',
          ),
        );
      schedules = ScheduleController()
        ..addSchedule(
          ScheduleModel(
            id: 'sch1',
            subjectId: name,
            dayOfWeek: now.weekday > 5 ? 1 : now.weekday,
            startTime: const TimeOfDay(hour: 10, minute: 0),
            endTime: const TimeOfDay(hour: 11, minute: 30),
            classroom: 'Edificio B-201',
            teacher: 'Dra. López Hernández',
          ),
        );
      notes = NoteController()
        ..setFoldersAndNotes(
          folders: [
            NoteFolderModel(
              id: 'f1',
              name: 'Unidad 1',
              subjectId: 's1',
              createdAt: now,
            ),
          ],
          notes: [
            NoteModel(
              id: 'n1',
              title: 'Resumen clase',
              content: 'Contenido de prueba',
              subjectId: 's1',
              createdAt: now,
              updatedAt: now,
            ),
          ],
        );
    });

    Future<void> pumpAt(WidgetTester tester, Widget child, Size size) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(wrapWithSize(child, size));
      await tester.pumpAndSettle();
    }

    testWidgets('el botón flotante mide al menos 68 px', (tester) async {
      await pumpAt(
        tester,
        TasksScreen(subjectController: subjects, taskController: tasks),
        mobileSize,
      );
      final size = tester.getSize(find.byType(FloatingActionButton));
      expect(size.height, greaterThanOrEqualTo(68));
    });

    testWidgets(
      'el botón de la barra superior mide 48 px en PC',
      (tester) async {
        await pumpAt(
          tester,
          TasksScreen(subjectController: subjects, taskController: tasks),
          desktopSize,
        );
        final size = tester.getSize(
          find.widgetWithText(FilledButton, 'Agregar Tarea'),
        );
        expect(size.height, 48);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.windows,
        TargetPlatform.android,
      }),
    );

    testWidgets('"+ Asistí" mide al menos 48 px y suma asistencia', (
      tester,
    ) async {
      await pumpAt(
        tester,
        ScheduleScreen(
          subjectController: subjects,
          scheduleController: schedules,
        ),
        mobileSize,
      );
      final button = find.widgetWithText(FilledButton, '+ Asistí');
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      await tester.tap(button);
      await tester.tap(find.widgetWithText(FilledButton, '+ Falté'));
      await tester.pumpAndSettle();
      expect(find.text('Asistidas: 1 • Faltas: 1'), findsOneWidget);
    });

    for (final width in [320.0, 390.0, 720.0, 1200.0]) {
      testWidgets('sin desbordes a ${width.toInt()} px', (tester) async {
        final size = Size(width, 800);
        final screens = <Widget>[
          TasksScreen(subjectController: subjects, taskController: tasks),
          ScheduleScreen(
            subjectController: subjects,
            scheduleController: schedules,
          ),
          SubjectScreen(
            controller: subjects,
            taskController: tasks,
            scheduleController: schedules,
          ),
          NotesScreen(noteController: notes, subjectController: subjects),
        ];
        for (final screen in screens) {
          await pumpAt(tester, screen, size);
          expect(tester.takeException(), isNull, reason: '$screen');
          if (screen is NotesScreen) {
            // Con una materia elegida aparecen los dos botones de agregar.
            await tester.tap(find.text(subjects.subjects.first.name).first);
            await tester.pumpAndSettle();
            expect(find.text('Nueva Carpeta'), findsOneWidget);
            expect(tester.takeException(), isNull, reason: '$screen + carpeta');
          }
          if (width < 720) {
            await tester.tap(find.text('Resumen'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '$screen resumen');
          }
        }

        final forms = <Widget>[
          TasksFormScreen(
            subjectController: subjects,
            taskToEdit: tasks.tasks.first,
          ),
          NoteFormScreen(
            noteController: notes,
            subjectController: subjects,
            noteToEdit: notes.notes.first,
          ),
          Scaffold(
            body: ScheduleFormSheet(
              initialDay: 1,
              subjectController: subjects,
              scheduleController: schedules,
              scheduleToEdit: schedules.schedules.first,
            ),
          ),
        ];
        for (final form in forms) {
          await pumpAt(tester, form, size);
          expect(tester.takeException(), isNull, reason: '$form');
        }
      });
    }
  });

  group('Iconos de materia', () {
    test('cada icono disponible se conserva al guardar y leer', () {
      for (final icon in SubjectModel.availableIcons) {
        final subject = SubjectModel(
          id: 's',
          name: 'M',
          color: Colors.blue,
          icon: icon,
        );
        expect(SubjectModel.fromJson(subject.toJson()).icon, icon);
      }
    });

    test('un icono desconocido usa el predeterminado', () {
      final json = SubjectModel(id: 's', name: 'M', color: Colors.blue).toJson()
        ..['icon'] = 1;
      expect(SubjectModel.fromJson(json).icon, Icons.book_rounded);
    });
  });

  group('BackupStorageService round-trip', () {
    test('generateBackupJsonString genera JSON válido para parseBackup', () {
      final subjectCtrl = SubjectController()
        ..addSubject(
          SubjectModel(id: 's1', name: 'Matemáticas', color: Colors.blue),
        );
      final scheduleCtrl = ScheduleController();
      final taskCtrl = TaskController();
      final noteCtrl = NoteController();

      final service = BackupStorageService();
      service.attachControllers(
        subjectController: subjectCtrl,
        scheduleController: scheduleCtrl,
        taskController: taskCtrl,
        noteController: noteCtrl,
      );
      addTearDown(service.detachControllers);

      final raw = service.generateBackupJsonString();
      final parsed = BackupStorageService.parseBackup(raw);
      expect(parsed.subjects.single.name, 'Matemáticas');
    });
  });
}
