import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sked_task/features/notes/note_rich_text.dart';

void main() {
  group('noteToPlainText', () {
    test('quita las marcas de formato', () {
      expect(
        noteToPlainText('**Negrita** *cursiva* __sub__ ==res=='),
        'Negrita cursiva sub res',
      );
    });

    test('convierte viñetas', () {
      expect(noteToPlainText('- uno\n- dos'), '• uno\n• dos');
    });

    test('marcas sin pareja se conservan como texto', () {
      expect(noteToPlainText('2 * 3 = 6'), '2 * 3 = 6');
      expect(noteToPlainText('a ** b'), 'a ** b');
    });

    test('notas antiguas sin formato no cambian', () {
      const old = 'Repasar capítulo 3\nEntregar el viernes';
      expect(noteToPlainText(old), old);
    });
  });

  group('RichNoteEditingController', () {
    test('envuelve la selección en negrita y la quita al repetir', () {
      final c = RichNoteEditingController(text: 'hola mundo');
      c.selection = const TextSelection(baseOffset: 5, extentOffset: 10);
      c.toggleFormat(NoteFormat.bold);
      expect(c.text, 'hola **mundo**');
      expect(c.activeFormats, contains(NoteFormat.bold));
      c.toggleFormat(NoteFormat.bold);
      expect(c.text, 'hola mundo');
    });

    test('sin selección inserta el par y deja el cursor en medio', () {
      final c = RichNoteEditingController(text: 'x');
      c.selection = const TextSelection.collapsed(offset: 1);
      c.toggleFormat(NoteFormat.highlight);
      expect(c.text, 'x====');
      expect(c.selection.baseOffset, 3);
    });

    test('formato en selección de varias líneas se aplica por línea', () {
      final c = RichNoteEditingController(text: '- uno\n- dos');
      c.selection = const TextSelection(baseOffset: 0, extentOffset: 11);
      c.toggleFormat(NoteFormat.italic);
      expect(c.text, '- *uno*\n- *dos*');
    });

    test('alterna lista con viñetas', () {
      final c = RichNoteEditingController(text: 'uno\ndos');
      c.selection = const TextSelection(baseOffset: 0, extentOffset: 7);
      c.toggleBulletList();
      expect(c.text, '- uno\n- dos');
      c.selection = const TextSelection(baseOffset: 0, extentOffset: 11);
      c.toggleBulletList();
      expect(c.text, 'uno\ndos');
    });

    test('Enter en una viñeta continúa la lista; en una vacía la termina', () {
      final c = RichNoteEditingController(text: '- uno');
      c.selection = const TextSelection.collapsed(offset: 5);
      c.value = const TextEditingValue(
        text: '- uno\n',
        selection: TextSelection.collapsed(offset: 6),
      );
      expect(c.text, '- uno\n- ');
      expect(c.selection.baseOffset, 8);

      c.value = const TextEditingValue(
        text: '- uno\n- \n',
        selection: TextSelection.collapsed(offset: 9),
      );
      expect(c.text, '- uno\n');
    });
  });
}
