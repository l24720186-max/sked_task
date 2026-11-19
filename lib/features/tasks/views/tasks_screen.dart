import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tasks_controller.dart';
import '../tasks_model.dart';
import 'tasks_form_screen.dart';
import 'widgets/task_tile.dart';
import '../../subjects/subject_controller.dart';

class TasksScreen extends StatefulWidget {
  final SubjectController subjectController;
  final TaskController taskController;

  const TasksScreen({
    super.key,
    required this.subjectController,
    required this.taskController,
  });

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  TaskController get _controller => widget.taskController;

  Future<void> _editTask(TasksModel task) async {
    HapticFeedback.lightImpact();
    final updatedTask = await Navigator.of(context).push<TasksModel>(
      MaterialPageRoute(
        builder: (context) => TasksFormScreen(
          taskToEdit: task,
          subjectController: widget.subjectController,
        ),
      ),
    );

    if (updatedTask != null) {
      _controller.updateTask(updatedTask);
    }
  }

  Future<void> _addNewTask() async {
    HapticFeedback.lightImpact();
    final newTask = await Navigator.of(context).push<TasksModel>(
      MaterialPageRoute(
        builder: (context) => TasksFormScreen(
          subjectController: widget.subjectController,
        ),
      ),
    );

    if (newTask != null) {
      _controller.addTask(newTask);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.task_alt_rounded,
                color: colorScheme.onPrimaryContainer,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                'Mis Tareas',
                style: TextStyle(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
        centerTitle: false,
        elevation: 0,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 720;

          final tasksSection = Column(
            children: [
              const SizedBox(height: 8),
              ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  final isFilterActive = _controller.selectedSubjectId != null ||
                      _controller.dateFilterOption != DateFilterOption.all ||
                      _controller.currentFilter != 'TODAS';

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                    child: Card(
                      elevation: 0.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: colorScheme.outlineVariant.withValues(alpha: 0.3)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            SegmentedButton<String>(
                              segments: const [
                                ButtonSegment(value: 'TODAS', label: Text('Todas')),
                                ButtonSegment(value: 'PENDIENTES', label: Text('Pendientes')),
                                ButtonSegment(value: 'COMPLETADAS', label: Text('Completadas')),
                              ],
                              selected: {_controller.currentFilter},
                              onSelectionChanged: (selection) {
                                HapticFeedback.selectionClick();
                                _controller.setFilter(selection.first);
                              },
                            ),
                            const SizedBox(height: 8),

                            Wrap(
                              spacing: 8.0,
                              runSpacing: 6.0,
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.3)),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _controller.selectedSubjectId ?? 'TODAS',
                                      isDense: true,
                                      hint: const Text('Materia'),
                                      items: [
                                        const DropdownMenuItem(
                                          value: 'TODAS',
                                          child: Text('📚 Todas las materias'),
                                        ),
                                        ..._controller.availableSubjectIds.map(
                                          (subject) => DropdownMenuItem(
                                            value: subject,
                                            child: Text('📖 $subject'),
                                          ),
                                        ),
                                      ],
                                      onChanged: (val) {
                                        HapticFeedback.selectionClick();
                                        _controller.setSubjectFilter(val);
                                      },
                                    ),
                                  ),
                                ),

                                ActionChip(
                                  avatar: const Icon(Icons.calendar_today_rounded, size: 16),
                                  label: Text(_getDateFilterLabel(_controller)),
                                  onPressed: () {
                                    HapticFeedback.lightImpact();
                                    _showDateFilterMenu(context);
                                  },
                                ),

                                if (isFilterActive)
                                  IconButton(
                                    icon: const Icon(Icons.filter_alt_off_rounded, color: Colors.redAccent, size: 20),
                                    tooltip: 'Limpiar filtros',
                                    onPressed: () {
                                      HapticFeedback.mediumImpact();
                                      _controller.resetFilters();
                                    },
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              Expanded(
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) {
                    if (_controller.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final tasks = _controller.filteredTasks;
                    final isFilterActive = _controller.selectedSubjectId != null ||
                        _controller.dateFilterOption != DateFilterOption.all ||
                        _controller.currentFilter != 'TODAS';

                    if (tasks.isEmpty) {
                      return _EmptyTasksWidget(
                        isFilterActive: isFilterActive,
                        onClearFilters: () => _controller.resetFilters(),
                        onAddTask: _addNewTask,
                      );
                    }

                    return ListView.builder(
                      itemCount: tasks.length,
                      padding: const EdgeInsets.only(bottom: 80),
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return TaskTile(
                          task: task,
                          onToggle: (_) => _controller.toggleTaskStatus(task.id),
                          onDelete: () => _showDeleteConfirmation(context, task.id),
                          onEdit: () => _editTask(task),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );

          final performanceSection = Container(
            color: colorScheme.primaryContainer.withValues(alpha: 0.1),
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) {
                return ListView(
                  padding: const EdgeInsets.all(12.0),
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.analytics_outlined, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Panel de Rendimiento',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    TaskPieChartCard(
                      completedPercentage: _controller.completionPercentage,
                      completedCount: _controller.completedTasksCount,
                      pendingCount: _controller.pendingTasksCount,
                    ),
                    const SizedBox(height: 16),

                    TaskBarChartCard(
                      lastWeekCount: _controller.lastWeekTasksCount,
                      thisWeekCount: _controller.thisWeekTasksCount,
                    ),
                    const SizedBox(height: 16),

                    EncouragementCard(
                      completedPercentage: _controller.completionPercentage,
                      thisWeekCount: _controller.thisWeekTasksCount,
                      lastWeekCount: _controller.lastWeekTasksCount,
                    ),
                  ],
                );
              },
            ),
          );

          if (isMobile) {
            return Column(
              children: [
                Expanded(child: tasksSection),
                ExpansionTile(
                  title: const Text('📊 Ver Rendimiento General', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  children: [
                    SizedBox(
                      height: 320,
                      child: performanceSection,
                    ),
                  ],
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: tasksSection),
              VerticalDivider(width: 1, thickness: 1, color: colorScheme.outlineVariant.withValues(alpha: 0.3)),
              Expanded(flex: 1, child: performanceSection),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewTask,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  String _getDateFilterLabel(TaskController controller) {
    switch (controller.dateFilterOption) {
      case DateFilterOption.today:
        return 'Fecha: Hoy';
      case DateFilterOption.thisWeek:
        return 'Fecha: Esta semana';
      case DateFilterOption.custom:
        if (controller.customSelectedDate != null) {
          final d = controller.customSelectedDate!;
          return 'Fecha: ${d.day}/${d.month}/${d.year}';
        }
        return 'Fecha personalizada';
      case DateFilterOption.all:
        return 'Fecha: Todas';
    }
  }

  void _showDateFilterMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.all_inclusive_rounded),
                title: const Text('Todas las fechas'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  _controller.setDateFilter(DateFilterOption.all);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.today_rounded),
                title: const Text('Para hoy'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  _controller.setDateFilter(DateFilterOption.today);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.date_range_rounded),
                title: const Text('Esta semana'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  _controller.setDateFilter(DateFilterOption.thisWeek);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit_calendar_rounded),
                title: const Text('Seleccionar una fecha específica...'),
                onTap: () async {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (pickedDate != null) {
                    _controller.setDateFilter(DateFilterOption.custom, customDate: pickedDate);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, String taskId) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Eliminar tarea'),
          content: const Text(
            '¿Estás seguro de que deseas eliminar esta tarea? Esta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                HapticFeedback.mediumImpact();
                Navigator.of(dialogContext).pop();
                _controller.deleteTask(taskId);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyTasksWidget extends StatelessWidget {
  final bool isFilterActive;
  final VoidCallback onClearFilters;
  final VoidCallback onAddTask;

  const _EmptyTasksWidget({
    required this.isFilterActive,
    required this.onClearFilters,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isFilterActive ? Icons.filter_alt_off_rounded : Icons.task_alt_rounded,
                size: 64,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isFilterActive ? 'Sin coincidencias' : '¡Todo al día!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              isFilterActive
                  ? 'No hay tareas registradas que coincidan con los filtros seleccionados.'
                  : 'No tienes tareas pendientes. ¡Aprovecha el tiempo o crea una nueva!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                if (isFilterActive) {
                  onClearFilters();
                } else {
                  onAddTask();
                }
              },
              icon: Icon(isFilterActive ? Icons.filter_alt_off_rounded : Icons.add_rounded),
              label: Text(isFilterActive ? 'Limpiar Filtros' : 'Crear Nueva Tarea'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskPieChartCard extends StatelessWidget {
  final double completedPercentage;
  final int completedCount;
  final int pendingCount;

  const TaskPieChartCard({
    super.key,
    required this.completedPercentage,
    required this.completedCount,
    required this.pendingCount,
  });

  @override
  Widget build(BuildContext context) {
    final total = completedCount + pendingCount;
    final targetValue = total == 0 ? 0.0 : completedPercentage;

    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Avance General',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
              ),
            ),
            const SizedBox(height: 14),

            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: targetValue),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutBack,
              builder: (context, value, child) {
                final double scaleFactor = total == 0 ? 0.9 : 0.9 + (value / 1000);

                return AnimatedScale(
                  scale: scaleFactor,
                  duration: const Duration(milliseconds: 300),
                  child: SizedBox(
                    height: 100,
                    width: 100,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          height: 90,
                          width: 90,
                          child: CircularProgressIndicator(
                            value: total == 0 ? 0 : value / 100,
                            strokeWidth: 12,
                            backgroundColor: Colors.orangeAccent.shade100,
                            color: Colors.green,
                          ),
                        ),
                        Text(
                          '${value.toInt()}%',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildLegend(Colors.green, 'Completadas ($completedCount)'),
                _buildLegend(Colors.orangeAccent.shade100, 'Pendientes ($pendingCount)'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String text) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

class TaskBarChartCard extends StatelessWidget {
  final int lastWeekCount;
  final int thisWeekCount;

  const TaskBarChartCard({
    super.key,
    required this.lastWeekCount,
    required this.thisWeekCount,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal = (lastWeekCount > thisWeekCount ? lastWeekCount : thisWeekCount);
    final effectiveMax = maxVal == 0 ? 5 : maxVal + 2;

    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Comparativa Semanal',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildBar(
                  context,
                  label: 'Sem. Pasada',
                  count: lastWeekCount,
                  maxVal: effectiveMax,
                  color: Colors.grey.shade400,
                ),
                _buildBar(
                  context,
                  label: 'Esta Semana',
                  count: thisWeekCount,
                  maxVal: effectiveMax,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBar(BuildContext context, {required String label, required int count, required int maxVal, required Color color}) {
    final double heightFactor = count / maxVal;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text('$count', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        const SizedBox(height: 4),

        AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          height: (80 * heightFactor).clamp(6.0, 80.0),
          width: 28,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),

        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }
}

class EncouragementCard extends StatelessWidget {
  final double completedPercentage;
  final int thisWeekCount;
  final int lastWeekCount;

  const EncouragementCard({
    super.key,
    required this.completedPercentage,
    required this.thisWeekCount,
    required this.lastWeekCount,
  });

  @override
  Widget build(BuildContext context) {
    String title = '¡A empezar!';
    String message = 'Agrega tu primera tarea para medir tu productividad.';
    IconData icon = Icons.rocket_launch_rounded;
    Color iconColor = Theme.of(context).colorScheme.primary;

    if (completedPercentage == 100 && (thisWeekCount > 0 || lastWeekCount > 0)) {
      title = '¡Excelente trabajo!';
      message = 'Has completado el 100% de tus tareas registradas.';
      icon = Icons.star_rounded;
      iconColor = Colors.amber;
    } else if (thisWeekCount >= lastWeekCount && thisWeekCount > 0) {
      title = '¡Buen ritmo!';
      message = 'Vas muy bien esta semana. ¡Sigue así!';
      icon = Icons.trending_up_rounded;
      iconColor = Colors.green;
    } else if (completedPercentage > 0) {
      title = '¡Sigue trabajando!';
      message = 'Llevas un ${completedPercentage.toInt()}% completado.';
      icon = Icons.directions_run_rounded;
      iconColor = Colors.orange;
    }

    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}