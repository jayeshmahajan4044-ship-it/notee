import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/notee_button.dart';
import '../../data/models/task_model.dart';
import '../providers/task_provider.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({
    super.key,
    this.taskId,
    this.initialDate,
  });

  final String? taskId;
  final DateTime? initialDate;

  bool get isEditing => taskId != null;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  TaskPriority _priority = TaskPriority.medium;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _loadingInitial = false;
  bool _clearDueDate = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    if (widget.isEditing) {
      _loadExistingTask();
    }
  }

  Future<void> _loadExistingTask() async {
    setState(() => _loadingInitial = true);
    final provider = context.read<TaskProvider>();
    final cached = provider.allUserTasks
        .where((t) => t.id == widget.taskId)
        .firstOrNull;
    final task = cached ?? await provider.fetchSingleTask(widget.taskId!);
    if (!mounted) return;
    if (task != null) {
      _titleController.text = task.title;
      _descriptionController.text = task.description;
      _priority = task.priority;
      if (task.dueDate != null) {
        final local = task.dueDate!.toLocal();
        _selectedDate = DateTime(local.year, local.month, local.day);
        if (local.hour != 23 || local.minute != 59) {
          _selectedTime = TimeOfDay(hour: local.hour, minute: local.minute);
        }
      }
    }
    setState(() => _loadingInitial = false);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  DateTime? _combineDueDateTime() {
    if (_selectedDate == null) return null;
    final time = _selectedTime ?? const TimeOfDay(hour: 23, minute: 59);
    return DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      time.hour,
      time.minute,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _clearDueDate = false;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedTime = picked;
        _selectedDate ??= DateTime.now();
        _clearDueDate = false;
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final provider = context.read<TaskProvider>();
    if (provider.isSubmitting) return;

    FocusScope.of(context).unfocus();
    final combinedDue = _combineDueDateTime();

    if (widget.isEditing) {
      final updated = await provider.updateTask(
        widget.taskId!,
        title: _titleController.text,
        description: _descriptionController.text,
        priority: _priority,
        dueDate: combinedDue,
        clearDueDate: _clearDueDate && combinedDue == null,
      );
      if (updated != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task updated')),
        );
        context.pop(true);
      }
    } else {
      final created = await provider.createTask(
        title: _titleController.text,
        description: _descriptionController.text,
        priority: _priority,
        dueDate: combinedDue,
      );
      if (created != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task saved')),
        );
        context.pop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.noteeColors;
    final provider = context.watch<TaskProvider>();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          tooltip: 'Cancel',
          icon: const Icon(LucideIcons.x, size: 20),
        ),
        title: Text(widget.isEditing ? 'Edit task' : 'Create task'),
      ),
      body: SafeArea(
        child: _loadingInitial
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.s12,
                  AppSpacing.screenHorizontal,
                  AppSpacing.s32,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (provider.errorMessage != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.s12),
                          decoration: BoxDecoration(
                            color: colors.error.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadii.input),
                          ),
                          child: Text(
                            provider.errorMessage!,
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: colors.error,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s16),
                      ],
                      Text(
                        'Task title',
                        style: context.textTheme.labelLarge,
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      TextFormField(
                        controller: _titleController,
                        autofocus: !widget.isEditing,
                        textCapitalization: TextCapitalization.sentences,
                        validator: AppValidators.taskTitle,
                        style: context.textTheme.titleLarge,
                        maxLines: 2,
                        minLines: 1,
                        decoration: const InputDecoration(
                          hintText: 'What do you want to get done?',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      Text(
                        'Notes (optional)',
                        style: context.textTheme.labelLarge?.copyWith(
                          color: colors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      TextFormField(
                        controller: _descriptionController,
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: 4,
                        minLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Add context, steps, or links...',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      Text(
                        'Priority',
                        style: context.textTheme.labelLarge,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      Row(
                        children: TaskPriority.values.map((p) {
                          final selected = _priority == p;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: p == TaskPriority.high ? 0 : AppSpacing.s8,
                              ),
                              child: InkWell(
                                onTap: () => setState(() => _priority = p),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.s12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? colors.primaryAccent
                                        : colors.primarySurface,
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.pill),
                                    border: Border.all(
                                      color: selected
                                          ? colors.primaryAccent
                                          : colors.border,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      p.label,
                                      style:
                                          context.textTheme.labelLarge?.copyWith(
                                        color: selected
                                            ? colors.onPrimaryAccent
                                            : colors.primaryText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Schedule',
                            style: context.textTheme.labelLarge,
                          ),
                          if (_selectedDate != null || _selectedTime != null)
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _selectedDate = null;
                                  _selectedTime = null;
                                  _clearDueDate = true;
                                });
                              },
                              child: const Text('Clear date'),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Row(
                        children: [
                          Expanded(
                            child: _PickerTile(
                              icon: LucideIcons.calendar,
                              label: _selectedDate != null
                                  ? DateFormatter.fullDate(_selectedDate!)
                                  : 'Due date',
                              isSelected: _selectedDate != null,
                              onTap: _pickDate,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: _PickerTile(
                              icon: LucideIcons.clock,
                              label: _selectedTime != null
                                  ? _selectedTime!.format(context)
                                  : 'Due time',
                              isSelected: _selectedTime != null,
                              onTap: _pickTime,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s32),
                      NoteePrimaryButton(
                        label: widget.isEditing ? 'Save changes' : 'Save task',
                        isLoading: provider.isSubmitting,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed:
                              provider.isSubmitting ? null : () => context.pop(),
                          child: const Text('Cancel'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.noteeColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.input),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s16,
        ),
        decoration: BoxDecoration(
          color: colors.primarySurface,
          borderRadius: BorderRadius.circular(AppRadii.input),
          border: Border.all(
            color: isSelected ? colors.secondaryAccent : colors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? colors.secondaryAccent : colors.secondaryText,
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodyMedium?.copyWith(
                  color:
                      isSelected ? colors.primaryText : colors.secondaryText,
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
