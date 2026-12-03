import 'package:flutter/material.dart';

/// Botón flotante para agregar elementos en pantallas angostas. Es más alto
/// que el estándar de Material para que sea fácil de ver y de tocar.
class AddActionFab extends StatelessWidget {
  /// Alto mínimo del botón.
  static const double height = 68;

  /// Separación entre dos botones apilados.
  static const double gap = 12;

  final VoidCallback onPressed;
  final IconData icon;
  final String label;

  /// Color más suave, para acciones que acompañan a la principal.
  final bool secondary;
  final Object? heroTag;

  const AddActionFab({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.secondary = false,
    this.heroTag,
  });

  /// Espacio que debe dejar libre una lista al final para que [count] botones
  /// apilados no tapen el último elemento.
  static double listBottomPadding({int count = 1}) =>
      height * count + gap * (count - 1) + 36;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Theme(
      data: theme.copyWith(
        floatingActionButtonTheme: theme.floatingActionButtonTheme.copyWith(
          extendedSizeConstraints: const BoxConstraints(minHeight: height),
        ),
      ),
      child: FloatingActionButton.extended(
        heroTag: heroTag ?? label,
        onPressed: onPressed,
        icon: Icon(icon, size: 28),
        label: Text(label),
        extendedPadding: const EdgeInsets.symmetric(horizontal: 24),
        extendedIconLabelSpacing: 12,
        extendedTextStyle: theme.textTheme.labelLarge?.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
        backgroundColor: secondary
            ? colorScheme.secondaryContainer
            : colorScheme.primary,
        foregroundColor: secondary
            ? colorScheme.onSecondaryContainer
            : colorScheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}

/// Versión para la barra superior en pantallas anchas (PC y web).
class AddActionBarButton extends StatelessWidget {
  static const double height = 48;

  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final bool secondary;

  const AddActionBarButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.secondary = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 22),
        label: Text(label),
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, height),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          // En escritorio Material compacta los botones; aquí se evita.
          visualDensity: VisualDensity.standard,
          textStyle: theme.textTheme.labelLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
          backgroundColor: secondary
              ? colorScheme.secondaryContainer
              : colorScheme.primary,
          foregroundColor: secondary
              ? colorScheme.onSecondaryContainer
              : colorScheme.onPrimary,
        ),
      ),
    );
  }
}
