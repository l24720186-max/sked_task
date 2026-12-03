import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Margen para formularios de página completa: en pantallas anchas centra el
/// contenido y lo limita a 720 px, sin reducir el área de desplazamiento.
EdgeInsets formPagePadding(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  return EdgeInsets.symmetric(
    horizontal: math.max(16, (width - 720) / 2),
    vertical: 16,
  );
}

/// Botón principal para guardar un formulario.
class FormSubmitButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String label;

  const FormSubmitButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 22),
      label: Text(label),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        visualDensity: VisualDensity.standard,
        textStyle: Theme.of(context).textTheme.labelLarge
            ?.copyWith(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// Botón cuadrado "+" del mismo alto que el campo que acompaña.
class FieldAddButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String tooltip;

  const FieldAddButton({
    super.key,
    required this.onPressed,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: const Icon(Icons.add_rounded, size: 28),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(56),
        visualDensity: VisualDensity.standard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

/// Campo que abre un selector (fecha u hora) con el aspecto de los campos de
/// texto del formulario.
class PickerField extends StatefulWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  State<PickerField> createState() => _PickerFieldState();
}

class _PickerFieldState extends State<PickerField> {
  bool _focused = false;
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: widget.onTap,
        onFocusChange: (value) => setState(() => _focused = value),
        onHover: (value) => setState(() => _hovering = value),
        borderRadius: BorderRadius.circular(14),
        child: InputDecorator(
          isFocused: _focused,
          isHovering: _hovering,
          decoration: InputDecoration(
            labelText: widget.label,
            prefixIcon: Icon(widget.icon),
          ),
          child: Text(
            widget.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
