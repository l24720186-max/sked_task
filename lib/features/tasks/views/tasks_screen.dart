import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/widgets/add_action_button.dart';
import '../../../core/widgets/delete_confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/module_title_badge.dart';
import '../../../core/widgets/panel_header.dart';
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
  /// En pantallas angostas: false = lista de tareas, true = resumen.
  bool _showSummary = false;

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
    final isMobile = MediaQuery.sizeOf(context).width < 720;
    final showFab = isMobile && !_showSummary;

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
                return EmptyStateWidget(
                  icon: isFilterActive
                      ? Icons.filter_alt_off_rounded
                      : Icons.task_alt_rounded,
                  title: isFilterActive
                      ? 'Sin coincidencias'
                      : '¡Todo al día!',
                  subtitle: isFilterActive
                      ? 'No hay tareas registradas que coincidan con los filtros seleccionados.'
                      : 'No tienes tareas pendientes. ¡Aprovecha el tiempo o crea una nueva!',
                  buttonLabel: isFilterActive
                      ? 'Limpiar Filtros'
                      : 'Crear Nueva Tarea',
                  buttonIcon: isFilterActive
                      ? Icons.filter_alt_off_rounded
                      : Icons.add_rounded,
                  onButtonPressed: isFilterActive
                      ? () => _controller.resetFilters()
                      : _addNewTask,
                );
              }

              return ListView.builder(
                itemCount: tasks.length,
                padding: EdgeInsets.only(bottom: isMobile ? AddActionFab.listBottomPadding() : 16),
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
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            children: [
              const PanelHeader(icon: Icons.analytics_outlined, title: 'Panel de Rendimiento'),
              const SizedBox(height: 16),

              TaskPieChartCard(
                completedPercentage: _controller.completionPercentage,
                completedCount: _controller.completedTasksCount,
                pendingCount: _controller.pendingTasksCount,
              )
                  .animate()
                  .fadeIn(duration: 400.ms, curve: Curves.easeOut)
                  .slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOut),
              const SizedBox(height: 16),

              TaskBarChartCard(
                lastWeekCount: _controller.lastWeekTasksCount,
                thisWeekCount: _controller.thisWeekTasksCount,
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 100.ms, curve: Curves.easeOut)
                  .slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOut),
              const SizedBox(height: 16),

              EncouragementCard(
                completedPercentage: _controller.completionPercentage,
                thisWeekCount: _controller.thisWeekTasksCount,
                lastWeekCount: _controller.lastWeekTasksCount,
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 200.ms, curve: Curves.easeOut)
                  .slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOut),
            ],
          );
        },
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const ModuleTitleBadge(
          icon: Icons.task_alt_rounded,
          title: 'Mis Tareas',
        ),
        centerTitle: false,
        elevation: 0,
        actions: [
          if (!isMobile)
            AddActionBarButton(
              onPressed: _addNewTask,
              icon: Icons.add_task_rounded,
              label: 'Agregar Tarea',
            ),
        ],
      ),
      body: isMobile
          ? Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          icon: Icon(Icons.list_alt_rounded),
                          label: Text('Tareas'),
                        ),
                        ButtonSegment(
                          value: true,
                          icon: Icon(Icons.pie_chart_rounded),
                          label: Text('Resumen'),
                        ),
                      ],
                      selected: {_showSummary},
                      showSelectedIcon: false,
                      onSelectionChanged: (sel) {
                        HapticFeedback.selectionClick();
                        setState(() => _showSummary = sel.first);
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: KeyedSubtree(
                      key: ValueKey<bool>(_showSummary),
                      child: _showSummary ? performanceSection : tasksSection,
                    ),
                  ),
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: tasksSection),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                ),
                Expanded(flex: 1, child: performanceSection),
              ],
            ),
      floatingActionButton: showFab
          ? AddActionFab(
              onPressed: _addNewTask,
              icon: Icons.add_task_rounded,
              label: 'Agregar Tarea',
            )
          : null,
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
    showDeleteConfirmationDialog(
      context: context,
      title: 'Eliminar tarea',
      message:
          '¿Estás seguro de que deseas eliminar esta tarea? Esta acción no se puede deshacer.',
      onConfirm: () => _controller.deleteTask(taskId),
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
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 6,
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
      mainAxisSize: MainAxisSize.min,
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