import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../application/supervisor_report.dart';

class SupervisorReportDetailPage extends StatefulWidget {
  const SupervisorReportDetailPage({
    super.key,
    required this.report,
    required this.controller,
  });

  final SupervisorReport report;
  final SupervisorReportController controller;

  @override
  State<SupervisorReportDetailPage> createState() => _SupervisorReportDetailPageState();
}

class _SupervisorReportDetailPageState extends State<SupervisorReportDetailPage> {
  late String _selectedStatus;
  late TextEditingController _commentController;
  late List<_EditableAction> _pendingActions;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.report.status;
    _commentController = TextEditingController();
    _pendingActions = widget.report.pendingActions
        .map(
          (action) => _EditableAction.fromExisting(action),
        )
        .toList();
  }

  @override
  void dispose() {
    _commentController.dispose();
    for (final editable in _pendingActions) {
      editable.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Detail Validasi'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 140),
        children: [
          _HeaderCard(report: widget.report),
          const SizedBox(height: 16),
          _StatusSelector(
            selected: _selectedStatus,
            onChanged: (value) => setState(() => _selectedStatus = value),
          ),
          const SizedBox(height: 16),
          _CommentComposer(controller: _commentController),
          const SizedBox(height: 16),
          _PendingActionSection(
            actions: _pendingActions,
            onAdd: () => _showActionDialog(),
            onEdit: (editable) => _showActionDialog(editable: editable),
            onDelete: (editable) {
              setState(() {
                editable.dispose();
                _pendingActions.remove(editable);
              });
            },
          ),
          const SizedBox(height: 16),
          _ActionList(actions: widget.report.completedActions, title: 'Tindakan Selesai'),
          const SizedBox(height: 16),
          _CommentList(comments: widget.report.comments),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _handleSave,
              child: const Text('Simpan Perubahan'),
            ),
          ),
        ),
      ),
    );
  }

  void _handleSave() {
    if (_selectedStatus != widget.report.status) {
      widget.controller.updateStatus(widget.report, _selectedStatus);
    }

    final note = _commentController.text.trim();
    if (note.isNotEmpty) {
      widget.controller.addComment(
        widget.report,
        SupervisorComment(
          author: 'Supervisor Dina',
          note: note,
          createdAt: DateTime.now(),
        ),
      );
    }

    final pending = <SupervisorActionItem>[];
    for (final editable in _pendingActions) {
      final title = editable.titleController.text.trim();
      final assignee = editable.assigneeController.text.trim();
      if (title.isEmpty || assignee.isEmpty) continue;
      pending.add(
        SupervisorActionItem(
          id: editable.original?.id ?? 'WO-${DateTime.now().millisecondsSinceEpoch % 10000}',
          title: title,
          assignee: assignee,
          dueDate:
              editable.dueDate ?? editable.original?.dueDate ?? DateTime.now().add(const Duration(days: 3)),
          status: editable.original?.status ?? ActionStatus.pending,
        ),
      );
    }
    widget.controller.replacePendingActions(
      target: widget.report,
      pending: pending,
    );

    Navigator.of(context).pop();
  }

  Future<void> _showActionDialog({_EditableAction? editable}) async {
    final isEdit = editable != null;
    final titleController = editable?.titleController ?? TextEditingController();
    final assigneeController = editable?.assigneeController ?? TextEditingController();
    DateTime? dueDate = editable?.dueDate ?? DateTime.now().add(const Duration(days: 3));

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isEdit ? 'Ubah Tindakan' : 'Tambah Tindakan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Judul tindakan'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: assigneeController,
                decoration: const InputDecoration(labelText: 'Penanggung jawab'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: dueDate ?? DateTime.now().add(const Duration(days: 3)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    dueDate = picked;
                    (ctx as Element).markNeedsBuild();
                  }
                },
                icon: const Icon(Icons.event),
                label: Text(
                  dueDate == null
                      ? 'Pilih tanggal jatuh tempo'
                      : 'Jatuh tempo: ${_formatDate(dueDate!)}',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (saved == true) {
      setState(() {
        if (editable != null) {
          editable.dueDate = dueDate;
        } else {
          _pendingActions.add(
            _EditableAction(
              original: null,
              titleController: titleController,
              assigneeController: assigneeController,
              dueDate: dueDate,
            ),
          );
        }
      });
    } else if (!isEdit) {
      titleController.dispose();
      assigneeController.dispose();
    }
  }
}

class _StatusSelector extends StatelessWidget {
  const _StatusSelector({required this.selected, required this.onChanged});

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final statuses = ['Safe', 'At-Risk', 'Dangerous'];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Status Validasi',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            children: statuses
                .map(
                  (status) => ChoiceChip(
                    label: Text(status),
                    selected: status == selected,
                    backgroundColor: Colors.grey.shade200,
                    selectedColor: AppColors.primaryBlue.withOpacity(0.2),
                    labelStyle: TextStyle(
                      color: status == selected ? AppColors.primaryBlue : AppColors.midnightBlue,
                    ),
                    onSelected: (_) => onChanged(status),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _CommentComposer extends StatelessWidget {
  const _CommentComposer({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catatan Supervisor',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            minLines: 3,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Tambahkan komentar atau instruksi terbaru...',
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingActionSection extends StatelessWidget {
  const _PendingActionSection({
    required this.actions,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<_EditableAction> actions;
  final VoidCallback onAdd;
  final void Function(_EditableAction editable) onEdit;
  final void Function(_EditableAction editable) onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Tindakan Pending',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (actions.isEmpty)
            Text(
              'Belum ada tindakan.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.slate),
            )
          else
            ...actions.map(
              (action) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE0E6F3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            action.titleController.text.isEmpty
                                ? 'Tanpa judul'
                                : action.titleController.text,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        IconButton(
                          onPressed: () => onEdit(action),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          onPressed: () => onDelete(action),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Penanggung jawab: '
                      '${action.assigneeController.text.isEmpty ? '-' : action.assigneeController.text}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.slate),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Jatuh tempo: ${_formatDate(action.dueDate ?? DateTime.now())}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.slate),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EditableAction {
  _EditableAction({
    this.original,
    required this.titleController,
    required this.assigneeController,
    required this.dueDate,
  });

  factory _EditableAction.fromExisting(SupervisorActionItem action) {
    return _EditableAction(
      original: action,
      titleController: TextEditingController(text: action.title),
      assigneeController: TextEditingController(text: action.assignee),
      dueDate: action.dueDate,
    );
  }

  final SupervisorActionItem? original;
  final TextEditingController titleController;
  final TextEditingController assigneeController;
  DateTime? dueDate;

  void dispose() {
    titleController.dispose();
    assigneeController.dispose();
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.report});

  final SupervisorReport report;

  @override
  Widget build(BuildContext context) {
    final inspectorReport = report.report;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  inspectorReport.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.midnightBlue,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              _StatusBadge(statusLabel: report.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            inspectorReport.location,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.slate),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 16, color: AppColors.slate),
              const SizedBox(width: 6),
              Text(
                _formatDate(inspectorReport.reportedAt),
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.slate),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.statusLabel});

  final String statusLabel;

  Color get _color {
    switch (statusLabel) {
      case 'Safe':
        return AppColors.safeGreen;
      case 'Dangerous':
        return AppColors.dangerRed;
      default:
        return AppColors.safetyAmber;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: _color.withOpacity(0.15),
      ),
      child: Text(
        statusLabel,
        style: TextStyle(color: _color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ActionList extends StatelessWidget {
  const _ActionList({required this.actions, required this.title});

  final List<SupervisorActionItem> actions;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          if (actions.isEmpty)
            Text(
              'Tidak ada data.',
              style:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
            )
          else
            ...actions.map(
              (action) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Icon(
                      action.status == ActionStatus.completed
                          ? Icons.check_circle
                          : Icons.timelapse,
                      color: action.status == ActionStatus.completed
                          ? AppColors.safeGreen
                          : AppColors.primaryBlue,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(action.title,
                              style: Theme.of(context).textTheme.bodyMedium),
                          Text(
                            '${action.assignee} • Batas ${_formatDate(action.dueDate)}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.slate),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '#${action.id}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.midnightBlue),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CommentList extends StatelessWidget {
  const _CommentList({required this.comments});

  final List<SupervisorComment> comments;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Komentar Sebelumnya',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          if (comments.isEmpty)
            Text(
              'Belum ada komentar.',
              style:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
            )
          else
            ...comments.map(
              (comment) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.comment, size: 16, color: AppColors.primaryBlue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(comment.author,
                              style: Theme.of(context).textTheme.bodyMedium),
                          Text(
                            comment.note,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.slate),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _timeAgo(comment.createdAt),
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.slate),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final year = date.year.toString();
  return '$day/$month/$year';
}

String _timeAgo(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 60) return '${diff.inMinutes}m lalu';
  if (diff.inHours < 24) return '${diff.inHours}j lalu';
  return '${diff.inDays}h lalu';
}
