import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../inspector/application/inspector_report.dart';
import '../../../inspector/presentation/pages/inspector_report_detail_page.dart';
import '../../application/supervisor_report.dart';
import 'supervisor_action_detail_page.dart';

const EdgeInsets _detailButtonPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);

Color _dailyStatusColor(String status) {
  final normalized = status.toLowerCase().replaceAll('-', '').replaceAll(' ', '');
  if (normalized.contains('safe')) return AppColors.safeGreen;
  if (normalized.contains('danger')) return AppColors.dangerRed;
  if (normalized.contains('repair')) return AppColors.primaryBlue;
  if (normalized.contains('risk')) return AppColors.safetyAmber;
  return AppColors.midnightBlue;
}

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
  late final String _reportId;
  late final TextEditingController _noteController;
  late String _selectedStatus;
  bool _statusDirty = false;

  @override
  void initState() {
    super.initState();
    _reportId = widget.report.report.id;
    _selectedStatus = widget.report.dailyStatus;
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  SupervisorReport get _currentReport {
    return widget.controller.reports.firstWhere(
      (report) => report.report.id == _reportId,
      orElse: () => widget.report,
    );
  }

  bool get _shouldAllowAction {
    final normalized = _selectedStatus.toLowerCase().replaceAll('-', '');
    return normalized.contains('risk') || normalized.contains('danger');
  }

  void _handleSave(SupervisorReport current) {
    if (_statusDirty && _selectedStatus != current.dailyStatus) {
      widget.controller.updateDailyStatus(current, _selectedStatus);
      _statusDirty = false;
    }
    final note = _noteController.text.trim();
    if (note.isNotEmpty) {
      widget.controller.addComment(
        current,
        SupervisorComment(
          author: 'Supervisor Dina',
          note: note,
          createdAt: DateTime.now(),
        ),
      );
      _noteController.clear();
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perubahan disimpan.')),
      );
    }
  }

  Future<void> _startCreateAction(SupervisorReport current) async {
    final action = await showModalBottomSheet<SupervisorActionItem>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _CreateActionSheet(
        parent: current,
        assignees: widget.controller.assignees,
      ),
    );
    if (action != null && mounted) {
      widget.controller.addAction(current, action);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SupervisorActionDetailPage(
            report: current,
            action: action,
            controller: widget.controller,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final report = _currentReport;
        if (!_statusDirty && report.dailyStatus != _selectedStatus) {
          _selectedStatus = report.dailyStatus;
        }
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            title: const Text('Detail Laporan'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 140),
            children: [
              _GlobalStatusCard(status: report.globalStatus),
              const SizedBox(height: 16),
              _CheckpointCard(report: report),
              const SizedBox(height: 16),
              _PhotoSection(photoUrls: report.report.photoUrls),
              const SizedBox(height: 16),
              _DescriptionCard(description: report.report.description),
              const SizedBox(height: 16),
              _DailyStatusSelector(
                selected: _selectedStatus,
                onChanged: (value) => setState(() {
                  _selectedStatus = value;
                  _statusDirty = true;
                }),
              ),
              const SizedBox(height: 16),
              _InspectorInfo(report: report.report),
              const SizedBox(height: 16),
              _ActionOverview(
                report: report,
                controller: widget.controller,
              ),
              const SizedBox(height: 16),
              _CommentComposer(controller: _noteController),
              const SizedBox(height: 16),
              _CommentTimeline(comments: report.comments),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_shouldAllowAction)
                    SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: () => _startCreateAction(report),
                        icon: const Icon(Icons.playlist_add_circle_outlined),
                        style: OutlinedButton.styleFrom(padding: _detailButtonPadding),
                        label: const Text('Create Action Item'),
                      ),
                    ),
                  if (_shouldAllowAction) const SizedBox(height: 12),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: () => _handleSave(report),
                      style: FilledButton.styleFrom(padding: _detailButtonPadding),
                      child: const Text('Mark as Reviewed'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GlobalStatusCard extends StatelessWidget {
  const _GlobalStatusCard({required this.status});

  final GlobalCheckpointStatus status;

  Color get _color {
    switch (status) {
      case GlobalCheckpointStatus.normal:
        return AppColors.safeGreen;
      case GlobalCheckpointStatus.underInvestigation:
        return AppColors.primaryBlue;
      case GlobalCheckpointStatus.underRepair:
        return AppColors.safetyAmber;
      case GlobalCheckpointStatus.closed:
        return AppColors.dangerRed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white,
      ),
      child: Row(
        children: [
          Icon(Icons.shield_outlined, color: _color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Global Checkpoint Status',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.slate, fontWeight: FontWeight.w600),
                ),
                Text(
                  status.label,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: AppColors.midnightBlue, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: _color.withOpacity(0.15),
            ),
            child: Text(
              status.label,
              style: TextStyle(color: _color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckpointCard extends StatelessWidget {
  const _CheckpointCard({required this.report});

  final SupervisorReport report;

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute WIB';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5E9F2)),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border(
          left: BorderSide(color: _dailyStatusColor(report.dailyStatus), width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            report.report.title,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(color: AppColors.midnightBlue, fontWeight: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            report.report.location,
            style:
                Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 18, color: AppColors.slate),
              const SizedBox(width: 6),
              Text(
                _formatDate(report.report.reportedAt),
                style:
                    Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.slate),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => InspectorReportDetailPage(report: report.report),
                    ),
                  );
                },
                icon: const Icon(Icons.open_in_new),
                label: const Text('Lihat Laporan'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhotoSection extends StatelessWidget {
  const _PhotoSection({required this.photoUrls});

  final List<String> photoUrls;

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
            'Dokumentasi',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (photoUrls.isEmpty)
            Text(
              'Tidak ada foto dilampirkan.',
              style:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
            )
          else
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) => ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Image.network(photoUrls[index], fit: BoxFit.cover),
                  ),
                ),
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemCount: photoUrls.length,
              ),
            ),
        ],
      ),
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({required this.description});

  final String description;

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
            'Deskripsi Temuan',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.midnightBlue),
          ),
        ],
      ),
    );
  }
}

class _DailyStatusSelector extends StatelessWidget {
  const _DailyStatusSelector({required this.selected, required this.onChanged});

  final String selected;
  final ValueChanged<String> onChanged;

  List<String> get statuses => const ['Safe', 'At-Risk', 'Dangerous', 'In-Repair'];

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
            'Validasi Status Harian',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            children: statuses
                .map(
                  (status) => ChoiceChip(
                    label: Text(status),
                    selected: selected == status,
                    onSelected: (_) => onChanged(status),
                    backgroundColor: _dailyStatusColor(status).withOpacity(0.08),
                    selectedColor: _dailyStatusColor(status).withOpacity(0.25),
                    labelStyle: TextStyle(
                      color: _dailyStatusColor(status),
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(color: _dailyStatusColor(status).withOpacity(0.6)),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _InspectorInfo extends StatelessWidget {
  const _InspectorInfo({required this.report});

  final InspectorReport report;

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
            'Data Inspektor',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          _InfoRow(label: 'Nama', value: report.inspectorName),
          const SizedBox(height: 8),
          _InfoRow(label: 'Shift', value: report.shift),
          const SizedBox(height: 8),
          _InfoRow(label: 'Lokasi GPS', value: report.locationDetail),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style:
                Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.midnightBlue, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _ActionOverview extends StatelessWidget {
  const _ActionOverview({required this.report, required this.controller});

  final SupervisorReport report;
  final SupervisorReportController controller;

  Color _priorityColor(ActionPriority priority) {
    switch (priority) {
      case ActionPriority.critical:
        return AppColors.dangerRed;
      case ActionPriority.high:
        return AppColors.safetyAmber;
      case ActionPriority.medium:
        return AppColors.primaryBlue;
      case ActionPriority.low:
        return AppColors.safeGreen;
    }
  }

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
                'Action Items',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              Text(
                '${report.actionItems.length} item',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.slate),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (report.actionItems.isEmpty)
            Text(
              'Belum ada action item pada checkpoint ini.',
              style:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
            )
          else
            ...report.actionItems.map(
              (action) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE5E9F2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              action.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _ActionStatusPill(status: action.status),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        action.description,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.slate),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: _priorityColor(action.priority).withOpacity(0.15),
                            ),
                            child: Text(
                              action.priority.label,
                              style: TextStyle(
                                color: _priorityColor(action.priority),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Text(
                            'Due ${action.dueDate.day}/${action.dueDate.month}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.midnightBlue),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Assigned to ${action.assignee}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.midnightBlue),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SupervisorActionDetailPage(
                                  report: report,
                                  action: action,
                                  controller: controller,
                                ),
                              ),
                            );
                          },
                          child: const Text('Kelola Action'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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
              hintText: 'Tambahkan catatan atau instruksi tindak lanjut...',
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentTimeline extends StatelessWidget {
  const _CommentTimeline({required this.comments});

  final List<SupervisorComment> comments;

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m lalu';
    if (diff.inHours < 24) return '${diff.inHours}j lalu';
    return '${diff.inDays}h lalu';
  }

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
            'Riwayat Validasi',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (comments.isEmpty)
            Text(
              'Belum ada komentar.',
              style:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
            )
          else
            ...comments.map(
              (comment) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.comment_outlined, size: 16, color: AppColors.primaryBlue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            comment.author,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            comment.note,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.midnightBlue),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _timeAgo(comment.createdAt),
                      style:
                          Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.slate),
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

class _ActionStatusPill extends StatelessWidget {
  const _ActionStatusPill({required this.status});

  final ActionStatus status;

  Color get _color {
    switch (status) {
      case ActionStatus.open:
        return AppColors.safetyAmber;
      case ActionStatus.inProgress:
        return AppColors.primaryBlue;
      case ActionStatus.waitingVerification:
      case ActionStatus.completed:
        return AppColors.midnightBlue;
      case ActionStatus.verified:
        return AppColors.safeGreen;
      case ActionStatus.closed:
        return AppColors.slate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: _color.withOpacity(0.15),
      ),
      child: Text(
        status.label,
        style: TextStyle(color: _color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}

class _CreateActionSheet extends StatefulWidget {
  const _CreateActionSheet({required this.parent, required this.assignees});

  final SupervisorReport parent;
  final List<String> assignees;

  @override
  State<_CreateActionSheet> createState() => _CreateActionSheetState();
}

class _CreateActionSheetState extends State<_CreateActionSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  ActionPriority _priority = ActionPriority.high;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 2));
  String? _selectedAssignee;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _selectedAssignee = widget.assignees.isNotEmpty ? widget.assignees.first : null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      initialDate: _dueDate,
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _submit() {
    final title = _titleController.text.trim();
    final desc = _descriptionController.text.trim();
    final assignee = _selectedAssignee ?? (widget.assignees.isNotEmpty ? widget.assignees.first : '');
    if (title.isEmpty || desc.isEmpty || assignee.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua field action item.')),
      );
      return;
    }
    final action = SupervisorActionItem(
      id: 'WO-${DateTime.now().millisecondsSinceEpoch % 100000}',
      title: title,
      description: desc,
      assignee: assignee,
      dueDate: _dueDate,
      priority: _priority,
      status: ActionStatus.open,
      updates: const [],
    );
    Navigator.of(context).pop(action);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Create Action Item',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              widget.parent.report.title,
              style:
                  Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.slate),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Judul Action'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Ditugaskan ke'),
              value: _selectedAssignee,
              items: widget.assignees
                  .map(
                    (assignee) => DropdownMenuItem(
                      value: assignee,
                      child: Text(assignee),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _selectedAssignee = value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ActionPriority>(
              value: _priority,
              decoration: const InputDecoration(labelText: 'Prioritas'),
              items: ActionPriority.values
                  .map((priority) => DropdownMenuItem(
                        value: priority,
                        child: Text(priority.label),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _priority = value ?? ActionPriority.high),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text('Jatuh tempo: ${_dueDate.day}/${_dueDate.month}/${_dueDate.year}'),
                ),
                TextButton(onPressed: _pickDueDate, child: const Text('Pilih tanggal')),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(padding: _detailButtonPadding),
                child: const Text('Simpan & Buka Detail Action'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
