import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sked_task/core/services/opened_file_service.dart';
import 'package:sked_task/core/theme/theme_controller.dart';
import 'package:sked_task/main.dart';
import 'package:toastification/toastification.dart';

const _saved =
    '[{"id":"a","name":"Historia","teacher":"","color":4280391411,"icon":57585}]';
const _backup =
    '{"app":"sked_task","version":1,"exportedAt":"2026-12-02T09:18:00",'
    '"subjects":[{"id":"b","name":"Química","teacher":"","color":4280391411,"icon":57585}],'
    '"schedules":[],"tasks":[],"noteFolders":[],"notes":[]}';

void main() {
  late List<Object> pending;

  setUp(() {
    SharedPreferences.setMockInitialValues({'sked_task_subjects': _saved});
    pending = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(OpenedFileService.channel, (call) async {
          if (pending.isEmpty) return null;
          final next = pending.removeAt(0);
          if (next is PlatformException) throw next;
          return next;
        });
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ToastificationWrapper(
        child: MaterialApp(
          home: MainNavigationScreen(themeController: ThemeController()),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  // Deja que los avisos se cierren para no terminar con temporizadores activos.
  Future<void> finishToasts(WidgetTester tester) async {
    // `toastification` es global: si queda un aviso, afecta a la siguiente prueba.
    toastification.dismissAll(delayForAnimation: false);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  Future<String?> savedSubjects() async =>
      (await SharedPreferences.getInstance()).getString('sked_task_subjects');

  testWidgets('cancelar conserva los datos actuales', (tester) async {
    pending.add(_backup);
    await pumpApp(tester);
    expect(find.text('Restaurar Respaldo'), findsOneWidget);
    expect(find.text('• 1 materias'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(await savedSubjects(), _saved);
  });

  testWidgets('aceptar reemplaza los datos', (tester) async {
    pending.add(_backup);
    await pumpApp(tester);
    await tester.tap(find.text('Reemplazar datos'));
    await finishToasts(tester);
    expect(await savedSubjects(), contains('Química'));
    expect(await savedSubjects(), isNot(contains('Historia')));
  });

  testWidgets('un archivo ajeno o ilegible no cambia nada', (tester) async {
    pending.addAll([
      '{"otra":"app"}',
      PlatformException(code: 'read_failed', message: 'No se pudo leer.'),
    ]);
    await pumpApp(tester);
    expect(find.text('Restaurar Respaldo'), findsNothing);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    // Los avisos se dibujan en una capa aparte que el buscador omite.
    expect(
      find.text('No se pudo abrir el archivo', skipOffstage: false),
      findsNWidgets(2),
    );
    expect(await savedSubjects(), _saved);
    await finishToasts(tester);
  });

  testWidgets('atiende un archivo que llega con la app abierta', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Restaurar Respaldo'), findsNothing);

    pending.add(_backup);
    tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      OpenedFileService.channel.name,
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('fileAvailable'),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();
    expect(find.text('Restaurar Respaldo'), findsOneWidget);
  });
}
