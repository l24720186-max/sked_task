import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

/// Envuelve una tarjeta con gestos de deslizamiento consistentes en todos los
/// módulos: hacia la derecha para editar y hacia la izquierda para eliminar.
class SlidableActionCard extends StatelessWidget {
  final Key slidableKey;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Widget child;
  final String editLabel;
  final String deleteLabel;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const SlidableActionCard({
    super.key,
    required this.slidableKey,
    required this.onEdit,
    required this.onDelete,
    required this.child,
    this.editLabel = 'Editar',
    this.deleteLabel = 'Eliminar',
    this.borderRadius = 16,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: padding,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Slidable(
          key: slidableKey,
          startActionPane: ActionPane(
            motion: const DrawerMotion(),
            children: [
              SlidableAction(
                onPressed: (_) {
                  HapticFeedback.lightImpact();
                  onEdit();
                },
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                icon: Icons.edit_rounded,
                label: editLabel,
              ),
            ],
          ),
          endActionPane: ActionPane(
            motion: const DrawerMotion(),
            children: [
              SlidableAction(
                onPressed: (_) {
                  HapticFeedback.mediumImpact();
                  onDelete();
                },
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                icon: Icons.delete_rounded,
                label: deleteLabel,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
