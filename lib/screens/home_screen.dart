import 'package:flutter/material.dart';

import '../models/task.dart';
import '../widgets/month_calendar.dart';
import '../widgets/task_tile.dart';

enum TaskView { home, all, pending, completed }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDate = DateTime.now();
  final List<Task> _tasks = [];

  TaskView _currentView = TaskView.home;

  String get _viewTitle {
    switch (_currentView) {
      case TaskView.home:
        return 'Gerenciador de Tarefas';
      case TaskView.all:
        return 'Todas as tarefas';
      case TaskView.pending:
        return 'Tarefas pendentes';
      case TaskView.completed:
        return 'Tarefas concluídas';
    }
  }

  List<Task> get _visibleTasks {
    List<Task> tasks;

    switch (_currentView) {
      case TaskView.home:
        tasks = _tasks
            .where(
              (task) =>
                  task.date.year == _selectedDate.year &&
                  task.date.month == _selectedDate.month &&
                  task.date.day == _selectedDate.day,
            )
            .toList();
        break;

      case TaskView.all:
        tasks = List.from(_tasks);
        break;

      case TaskView.pending:
        tasks = _tasks.where((task) => !task.isCompleted).toList();
        break;

      case TaskView.completed:
        tasks = _tasks.where((task) => task.isCompleted).toList();
        break;
    }

    tasks.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }

      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });

    return tasks;
  }

  Future<void> _addTask() async {
    final newTask = await showDialog<Task>(
      context: context,
      builder: (context) => AddTaskDialog(date: _selectedDate),
    );

    if (newTask == null || !mounted) return;

    setState(() {
      _tasks.add(newTask);
    });
  }

  Future<void> _editTask(Task task) async {
    final updatedTask = await showDialog<Task>(
      context: context,
      builder: (context) => AddTaskDialog(date: task.date, initialTask: task),
    );

    if (updatedTask == null || !mounted) return;

    setState(() {
      final index = _tasks.indexOf(task);

      if (index != -1) {
        _tasks[index] = updatedTask;
      }
    });
  }

  void _toggleTask(Task task, bool completed) {
    setState(() {
      task.isCompleted = completed;
    });
  }

  void _toggleSubtask(Task task, Subtask subtask, bool completed) {
    setState(() {
      subtask.isCompleted = completed;
    });
  }

  void _deleteTask(Task task) {
    setState(() {
      _tasks.remove(task);
    });
  }

  void _selectView(BuildContext context, TaskView view) {
    setState(() {
      _currentView = view;
    });

    Navigator.pop(context);
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Widget _buildCounter({
    required String label,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF14243D),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF263B59)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count',
                    style: TextStyle(
                      color: color,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFF9BAFCB),
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTask(Task task) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_currentView != TaskView.home)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6, top: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: Color(0xFF9BAFCB),
                ),
                const SizedBox(width: 6),
                Text(
                  _formatDate(task.date),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: const Color(0xFF9BAFCB)),
                ),
              ],
            ),
          ),
        TaskTile(
          task: task,
          onChanged: (value) => _toggleTask(task, value),
          onDelete: () => _deleteTask(task),
          onEdit: () => _editTask(task),
          onSubtaskChanged: (subtask, value) {
            _toggleSubtask(task, subtask, value);
          },
        ),
      ],
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required TaskView view,
  }) {
    final selected = _currentView == view;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: ListTile(
        leading: Icon(
          icon,
          color: selected ? const Color(0xFF2589FF) : const Color(0xFF9BAFCB),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: selected ? const Color(0xFFE8F0FF) : const Color(0xFFB7C6DC),
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        selected: selected,
        selectedTileColor: const Color(0xFF1B3557),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () => _selectView(context, view),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isHome = _currentView == TaskView.home;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: const Color(0xFF14243D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF263B59)),
      ),
      child: Column(
        children: [
          Icon(
            isHome ? Icons.event_note_rounded : Icons.inbox_outlined,
            size: 42,
            color: const Color(0xFF2589FF),
          ),
          const SizedBox(height: 12),
          Text(
            isHome
                ? 'Nenhuma tarefa para este dia'
                : 'Nenhuma tarefa encontrada',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFE8F0FF),
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isHome
                ? 'Adicione uma tarefa para começar a organizar seu dia.'
                : 'As tarefas desta seção aparecerão aqui.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF9BAFCB),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          if (isHome) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _addTask,
              icon: const Icon(Icons.add),
              label: const Text('Adicionar tarefa'),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedTasks = _visibleTasks;

    final pendingCount = selectedTasks
        .where((task) => !task.isCompleted)
        .length;

    final completedCount = selectedTasks
        .where((task) => task.isCompleted)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _viewTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          if (_currentView != TaskView.home)
            IconButton(
              onPressed: _addTask,
              icon: const Icon(Icons.add_rounded),
              tooltip: 'Adicionar tarefa',
            ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF0E192B),
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                height: 170,
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  color: Color(0xFF14243D),
                  border: Border(bottom: BorderSide(color: Color(0xFF263B59))),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B3557),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.calendar_month_rounded,
                        color: Color(0xFF2589FF),
                        size: 29,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Gerenciador de Tarefas',
                      style: TextStyle(
                        color: Color(0xFFE8F0FF),
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Organize suas atividades',
                      style: TextStyle(color: Color(0xFF9BAFCB), fontSize: 12),
                    ),
                  ],
                ),
              ),

              const Padding(
                padding: EdgeInsets.fromLTRB(20, 22, 20, 8),
                child: Text(
                  'MENU PRINCIPAL',
                  style: TextStyle(
                    color: Color(0xFF647C9D),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),

              _buildDrawerItem(
                icon: Icons.home_outlined,
                title: 'Início',
                view: TaskView.home,
              ),
              _buildDrawerItem(
                icon: Icons.list_alt_rounded,
                title: 'Todas as tarefas',
                view: TaskView.all,
              ),
              _buildDrawerItem(
                icon: Icons.pending_actions_rounded,
                title: 'Pendentes',
                view: TaskView.pending,
              ),
              _buildDrawerItem(
                icon: Icons.task_alt_rounded,
                title: 'Concluídas',
                view: TaskView.completed,
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_currentView == TaskView.home) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF14243D),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF263B59)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    color: Color(0xFF2589FF),
                    size: 22,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Organize suas atividades e acompanhe seu progresso. '
                      'Selecione uma data no calendário para visualizar '
                      'ou adicionar tarefas.',
                      style: TextStyle(
                        color: Color(0xFFB7C6DC),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            MonthCalendar(
              selectedDate: _selectedDate,
              taskDates: _tasks.map((task) => task.date).toList(),
              onDateSelected: (date) {
                setState(() {
                  _selectedDate = date;
                });
              },
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: Text(
                    'Tarefas do dia',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                FilledButton.icon(
                  onPressed: _addTask,
                  icon: const Icon(Icons.add, size: 19),
                  label: const Text('Adicionar'),
                ),
              ],
            ),
          ] else ...[
            Text(
              _currentView == TaskView.all
                  ? 'Consulte todas as tarefas cadastradas.'
                  : _currentView == TaskView.pending
                  ? 'Aqui estão as tarefas que ainda precisam ser feitas.'
                  : 'Aqui estão as tarefas que você já concluiu.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: const Color(0xFF9BAFCB), height: 1.5),
            ),
            const SizedBox(height: 20),
          ],

          const SizedBox(height: 12),

          Row(
            children: [
              _buildCounter(
                label: 'Pendentes',
                count: pendingCount,
                icon: Icons.pending_actions_rounded,
                color: const Color(0xFF4DA3FF),
              ),
              const SizedBox(width: 12),
              _buildCounter(
                label: 'Concluídas',
                count: completedCount,
                icon: Icons.check_circle_outline_rounded,
                color: const Color(0xFF55D6A5),
              ),
            ],
          ),

          if (_currentView == TaskView.home) ...[
            const SizedBox(height: 14),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Marque a caixa para concluir uma tarefa. '
                'Se necessário, desmarque para deixá-la pendente novamente.',
                style: TextStyle(
                  color: Color(0xFF9BAFCB),
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),

          if (selectedTasks.isEmpty)
            _buildEmptyState()
          else
            ...selectedTasks.map(_buildTask),
        ],
      ),
    );
  }
}

class AddTaskDialog extends StatefulWidget {
  const AddTaskDialog({super.key, required this.date, this.initialTask});

  final DateTime date;
  final Task? initialTask;

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _subtasksController;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(
      text: widget.initialTask?.title ?? '',
    );

    _descriptionController = TextEditingController(
      text: widget.initialTask?.description ?? '',
    );

    _subtasksController = TextEditingController(
      text:
          widget.initialTask?.subtasks
              .map((subtask) => subtask.title)
              .join('\n') ??
          '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _subtasksController.dispose();
    super.dispose();
  }

  void _saveTask() {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty) return;

    final previousStates = {
      for (final subtask in widget.initialTask?.subtasks ?? <Subtask>[])
        subtask.title: subtask.isCompleted,
    };

    final subtasks = _subtasksController.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map(
          (line) =>
              Subtask(title: line, isCompleted: previousStates[line] ?? false),
        )
        .toList();

    final task = Task(
      title: title,
      description: description.isEmpty ? null : description,
      date: widget.date,
      isCompleted: widget.initialTask?.isCompleted ?? false,
      subtasks: subtasks,
    );

    Navigator.pop(context, task);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialTask != null;

    return AlertDialog(
      title: Text(
        isEditing ? 'Editar tarefa' : 'Nova tarefa',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Título',
                hintText: 'O que você precisa fazer?',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Descrição (opcional)',
                hintText: 'Descreva os detalhes da tarefa...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes_rounded),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _subtasksController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Subtarefas (opcional)',
                hintText: 'Digite uma subtarefa por linha',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.checklist_rounded),
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saveTask,
          child: Text(isEditing ? 'Salvar' : 'Adicionar'),
        ),
      ],
    );
  }
}
