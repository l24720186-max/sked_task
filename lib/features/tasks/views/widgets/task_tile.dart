import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/widgets/slidable_action_card.dart';
import '../../tasks_model.dart';

class TaskTile extends StatefulWidget {
  final TasksModel task;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final double scale = _isPressed ? 0.97 : (widget.task.isCompleted ? 0.99 : 1.0);
    final colorScheme = Theme.of(context).colorScheme;

    return SlidableActionCard(
      slidableKey: ValueKey(widget.task.id),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      borderRadius: 16,
      onEdit: widget.onEdit,
      onDelete: widget.onDelete,
      child: GestureDetector(
            onTapDown: (_) {
              HapticFeedback.selectionClick();
              setState(() => _isPressed = true);
            },
            onTapUp: (_) => setState(() => _isPressed = false),
            onTapCancel: () => setState(() => _isPressed = false),
            onTap: () {
              HapticFeedback.lightImpact();
              widget.onEdit();
            },
            child: AnimatedScale(
              scale: scale,
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  color: widget.task.isCompleted
                      ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.3)
                      : Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: widget.task.isCompleted
                        ? Colors.green.withValues(alpha: 0.3)
                        : colorScheme.outlineVariant.withValues(alpha: 0.35),
                    width: 1,
                  ),
                  boxShadow: widget.task.isCompleted
                      ? []
                      : [
                          BoxShadow(
                            color: colorScheme.shadow.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: Checkbox(
                    value: widget.task.isCompleted,
                    onChanged: (val) {
                      HapticFeedback.mediumImpact();
                      widget.onToggle(val);
                    },
                    activeColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  ),
                  title: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 250),
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      decoration: widget.task.isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                      fontWeight: FontWeight.w600,
                      color: widget.task.isCompleted
                          ? colorScheme.onSurfaceVariant.withValues(alpha: 0.6)
                          : colorScheme.onSurface,
                      fontSize: 15,
                    ),
                    child: Text(widget.task.title),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.task.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 250),
                          opacity: widget.task.isCompleted ? 0.5 : 0.85,
                          child: Text(
                            widget.task.description,
                            style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              widget.task.subjectId,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 13,
                                color: widget.task.isCompleted ? Colors.grey : colorScheme.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${widget.task.dueDate.day}/${widget.task.dueDate.month}/${widget.task.dueDate.year}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: widget.task.isCompleted ? Colors.grey : colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit_outlined, color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7)),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          widget.onEdit();
                        },
                        tooltip: 'Editar tarea',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          widget.onDelete();
                        },
                        tooltip: 'Eliminar tarea',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
  }
}