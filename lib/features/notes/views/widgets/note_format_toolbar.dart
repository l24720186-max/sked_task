import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../note_rich_text.dart';

/// Barra de formato del editor de notas.
class NoteFormatToolbar extends StatelessWidget {
  final RichNoteEditingController controller;
  final FocusNode focusNode;

  const NoteFormatToolbar({
    super.key,
    required this.controller,
    required this.focusNode,
  });

  void _run(VoidCallback action) {
    HapticFeedback.selectionClick();
    action();
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final active = controller.activeFormats;

        Widget button({
          required IconData icon,
          required String tooltip,
          required bool selected,
          required VoidCallback onPressed,
        }) {
          return IconButton(
            tooltip: tooltip,
            isSelected: selected,
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              backgroundColor: selected
                  ? colorScheme.primaryContainer
                  : Colors.transparent,
              foregroundColor: selected
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: Icon(icon, size: 21),
            onPressed: () => _run(onPressed),
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            children: [
              button(
                icon: Icons.format_bold_rounded,
                tooltip: 'Negrita',
                selected: active.contains(NoteFormat.bold),
                onPressed: () => controller.toggleFormat(NoteFormat.bold),
              ),
              button(
                icon: Icons.format_italic_rounded,
                tooltip: 'Cursiva',
                selected: active.contains(NoteFormat.italic),
                onPressed: () => controller.toggleFormat(NoteFormat.italic),
              ),
              button(
                icon: Icons.format_underlined_rounded,
                tooltip: 'Subrayado',
                selected: active.contains(NoteFormat.underline),
                onPressed: () => controller.toggleFormat(NoteFormat.underline),
              ),
              button(
                icon: Icons.border_color_rounded,
                tooltip: 'Resaltar',
                selected: active.contains(NoteFormat.highlight),
                onPressed: () => controller.toggleFormat(NoteFormat.highlight),
              ),
              Container(
                width: 1,
                height: 22,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                color: colorScheme.outlineVariant,
              ),
              button(
                icon: Icons.format_list_bulleted_rounded,
                tooltip: 'Lista con viñetas',
                selected: controller.isBulletActive,
                onPressed: controller.toggleBulletList,
              ),
            ],
          ),
        );
      },
    );
  }
}
