# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

"Sked & Task" is a Flutter app for students that manages subjects (materias), class schedules with attendance (horarios), tasks (tareas), and quick notes organized in folders (notas). All data is stored on the device. There is no backend. UI text and code comments are in **Spanish**, so keep new user-facing strings in Spanish.

## Commands

```bash
flutter pub get                 # install dependencies
flutter run                     # run (add -d windows / -d chrome / -d <device-id>)
flutter analyze                 # lint (flutter_lints; platform dirs and build/ are excluded)
flutter test                    # all tests
flutter test test/widget_test.dart                  # single file
flutter test --plain-name "<test name>"             # single test by name
dart format lib test
```

`test/widget_test.dart` is still the default counter template and fails against the current app. Replace it rather than trusting it.

Running `flutter pub get` regenerates the files under `linux/flutter`, `macos/Flutter` and `windows/flutter` (`generated_plugin_registrant.*`, `generated_plugins.cmake`). Diffs in those files are expected.

## Architecture

The code is split into features: `lib/features/<feature>/` holds `<x>_model.dart` and `<x>_controller.dart`, with screens under `views/`. Shared pieces live in `lib/core/` (`services/`, `widgets/`).

**State management is plain `ChangeNotifier`. No Provider, Riverpod or similar is used.**
- `lib/main.dart` → `_MainNavigationScreenState` creates the four controllers (`SubjectController`, `TaskController`, `ScheduleController`, `NoteController`) once and passes them to screens through constructors. Screens rebuild with `ListenableBuilder`, using `Listenable.merge` when they need several controllers.
- `main.dart` also holds the bottom `NavigationBar` (5 tabs), the theme-mode state (`MyApp`) and the whole `SettingsScreen`. Settings is not under `features/`.
- To add a feature, create its controller in `_MainNavigationScreenState`, pass it down, and add it to `BackupStorageService`.

**Persistence goes through one place: `lib/core/services/backup_storage_service.dart`.**
- `attachControllers` adds a listener to each controller. Any `notifyListeners()` automatically re-serializes that controller's whole list to `SharedPreferences` (keys `sked_task_*`). Controllers never save anything themselves. As a result, UI-only state that lives in a controller also triggers a full re-save whenever it calls `notifyListeners()`. `TaskController`'s filters (`setFilter`, `setSubjectFilter`, `setDateFilter`) are an example.
- Loading, import and clear set `_isSyncing = true` so the bulk `setX(...)` calls don't trigger saves. Controllers therefore need `setX(list)` and `clear()` methods for these bulk operations.
- JSON backup export/import (`file_picker`, `share_plus`, `path_provider`) uses the format `{app, version: 1, exportedAt, subjects, schedules, tasks, noteFolders, notes}`. If you change a model's `toJson`/`fromJson`, keep `fromJson` tolerant of older payloads, because both stored prefs and old backup files go through it.
- Models store `Color` as `toARGB32()` and `IconData` as `codePoint`. Icons are looked up in the constant list `SubjectModel.availableIcons`; never build `IconData` at runtime, because it breaks release builds (icon tree shaking).

**How records point to subjects. This is inconsistent, so watch out:**
- `NoteModel` / `NoteFolderModel.subjectId` holds the subject's real `id`.
- `TasksModel.subjectId` and `ScheduleModel.subjectId` actually hold the subject **name**. Forms save `subject.name`, and screens match with `s.name == item.subjectId`. Renaming a subject therefore breaks the link for tasks and schedules.
- `SubjectController.deleteSubject` does not cascade. Tasks, schedules and notes for that subject stay behind.

**UI conventions:** Material 3 with `ColorScheme.fromSeed(Colors.blue)` and the Plus Jakarta Sans font, bundled in `assets/fonts/`. Feedback toasts use `toastification` (the app is wrapped in `ToastificationWrapper`). Swipe actions use `flutter_slidable` and animations use `flutter_animate`. Interactions call `HapticFeedback.*`. Reusable pieces are in `lib/core/widgets/` (empty state, delete confirmation dialog, module title badge).

Several files are empty placeholders: `features/notes/notes_{controller,model,view}.dart`, `notes/views/notes_detail_screen.dart`, `features/tasks/tasks_view.dart`, `features/sync_backup/sync_controller.dart`. The live notes code is in `note_controller.dart` / `note_model.dart` (singular).
