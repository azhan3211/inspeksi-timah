import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../inspector/presentation/pages/inspector_report_detail_page.dart';
import '../../application/supervisor_report.dart';

class SupervisorReportDetailPage extends StatelessWidget {
  const SupervisorReportDetailPage({
    super.key,
    required this.report,
    required this.controller,
  });

  final SupervisorReport report;
  final SupervisorReportController controller;

  @override
  Widget build(BuildContext context) {
    final inspectorReport = report.report;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Validasi'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => InspectorReportDetailPage(report: inspectorReport),
                ),
              );
            },
            child: const Text('Lihat Lap.'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        children: [
          _HeaderCard(report: report),
          const SizedBox(height: 16),
          _ActionList(actions: report.pendingActions, title: 'Tindakan Pending'),
          const SizedBox(height: 12),
          _ActionList(actions: report.completedActions, title: 'Tindakan Selesai'),
          const SizedBox(height: 12),
          _CommentList(comments: report.comments),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: () => _showValidateSheet(context),
                        icon: const Icon(Icons.verified_user),
                        label: const Text('Validasi Status'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue.withOpacity(0.15),
                          foregroundColor: AppColors.primaryBlue,
                        ),
                        onPressed: () => _showActionSheet(context),
                        icon: const Icon(Icons.playlist_add),
                        label: const Text('Tambah Aksi'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showCommentSheet(context),
                  icon: const Icon(Icons.add_comment_outlined),
                  label: const Text('Tambah Komentar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showValidateSheet(BuildContext context) async {
    final statuses = ['Safe', 'At-Risk', 'Dangerous'];
    String selected = report.status;
    final noteController = TextEditingController();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return _BottomSheetWrapper(
          child: StatefulBuilder(
            builder: (ctx, setStateSheet) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Validasi Status', style: Theme.of(ctx).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    children: statuses
                        .map(
                          (status) => ChoiceChip(
                            label: Text(status),
                            selected: selected == status,
                            onSelected: (_) => setStateSheet(() => selected = status),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        controller.updateStatus(report, selected);
                        final note = noteController.text.trim();
                        if (note.isNotEmpty) {
                          controller.addComment(
                            report,
                            SupervisorComment(
                              author: 'Supervisor Dina',
                              note: 'Validasi: $note',
                              createdAt: DateTime.now(),
                            ),
                          );
                        }
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Simpan'),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _showCommentSheet(BuildContext context) async {
    final controllerText = TextEditingController();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return _BottomSheetWrapper(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Tambah Komentar', style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextField(
                controller: controllerText,
                minLines: 3,
                maxLines: 4,
                decoration: const InputDecoration(hintText: 'Catatan supervisor'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final note = controllerText.text.trim();
                    if (note.isEmpty) return;
                    controller.addComment(
                      report,
                      SupervisorComment(
                        author: 'Supervisor Dina',
                        note: note,
                        createdAt: DateTime.now(),
                      ),
                    );
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Simpan Komentar'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showActionSheet(BuildContext context) async {
    final titleController = TextEditingController();
    final assigneeController = TextEditingController();
    DateTime? selectedDue;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return _BottomSheetWrapper(
          child: StatefulBuilder(
            builder: (ctx, setStateSheet) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tambah Tindakan', style: Theme.of(ctx).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Judul'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: assigneeController,
                    decoration: const InputDecoration(labelText: 'Penanggung jawab'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        initialDate:
                            selectedDue ?? DateTime.now().add(const Duration(days: 2)),
                      );
                      if (picked != null) {
                        setStateSheet(() => selectedDue = picked);
                      }
                    },
                    icon: const Icon(Icons.event),
                    label: Text(
                      selectedDue == null
                          ? 'Pilih tanggal jatuh tempo'
                          : 'Jatuh tempo: ${_formatDate(selectedDue!)}',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        final title = titleController.text.trim();
                        final assignee = assigneeController.text.trim();
                        final due =
                            selectedDue ?? DateTime.now().add(const Duration(days: 3));
                        if (title.isEmpty || assignee.isEmpty) return;
                        controller.addAction(
                          report,
                          SupervisorActionItem(
                            id: 'WO-${DateTime.now().millisecondsSinceEpoch % 10000}',
                            title: title,
                            assignee: assignee,
                            dueDate: due,
                            status: ActionStatus.pending,
                          ),
                        );
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Simpan Tindakan'),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }
}

class _BottomSheetWrapper extends StatelessWidget {
  const _BottomSheetWrapper({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        child: child,
      ),
    );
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

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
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
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.slate),
            )
          else
            ...actions.map(
              (action) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Icon(
                      action.status == ActionStatus.completed
                          ? Icons.check_circle
                          : action.status == ActionStatus.inProgress
                              ? Icons.timelapse
                              : Icons.radio_button_unchecked,
                      color: action.status == ActionStatus.completed
                          ? AppColors.safeGreen
                          : action.status == ActionStatus.inProgress
                              ? AppColors.primaryBlue
                              : AppColors.safetyAmber,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            action.title,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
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

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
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
            'Komentar Supervisor',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          if (comments.isEmpty)
            Text(
              'Belum ada komentar.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.slate),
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
                          Text(comment.author, style: Theme.of(context).textTheme.bodyMedium),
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

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m lalu';
    if (diff.inHours < 24) return '${diff.inHours}j lalu';
    return '${diff.inDays}h lalu';
  }
}
