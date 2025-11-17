import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../inspector/presentation/pages/inspector_report_detail_page.dart';
import '../../application/supervisor_report.dart';

const EdgeInsets _actionButtonPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);

Color _dailyStatusColor(String status) {
  final normalized = status.toLowerCase().replaceAll('-', '').replaceAll(' ', '');
  if (normalized.contains('safe')) return AppColors.safeGreen;
  if (normalized.contains('danger')) return AppColors.dangerRed;
  if (normalized.contains('repair')) return AppColors.primaryBlue;
  if (normalized.contains('risk')) return AppColors.safetyAmber;
  return AppColors.midnightBlue;
}

class SupervisorActionDetailPage extends StatefulWidget {
  const SupervisorActionDetailPage({
    super.key,
    required this.report,
    required this.action,
    required this.controller,
  });

  final SupervisorReport report;
  final SupervisorActionItem action;
  final SupervisorReportController controller;

  @override
  State<SupervisorActionDetailPage> createState() => _SupervisorActionDetailPageState();
}

class _SupervisorActionDetailPageState extends State<SupervisorActionDetailPage> {
  late final String _reportId;
  late final String _actionId;

  @override
  void initState() {
    super.initState();
    _reportId = widget.report.report.id;
    _actionId = widget.action.id;
  }

  SupervisorReport get _currentReport {
    return widget.controller.reports.firstWhere(
      (report) => report.report.id == _reportId,
      orElse: () => widget.report,
    );
  }

  SupervisorActionItem? get _currentAction {
    final report = _currentReport;
    try {
      return report.actionItems.firstWhere((action) => action.id == _actionId);
    } catch (_) {
      return null;
    }
  }

  void _updateAction(SupervisorActionItem updated) {
    widget.controller.updateAction(target: _currentReport, updated: updated);
  }

  Future<void> _changeStatus(ActionStatus status) async {
    final action = _currentAction;
    if (action == null) return;
    if (action.status == status) return;
    _updateAction(action.copyWith(status: status));
  }

  Future<void> _reassign() async {
    final action = _currentAction;
    if (action == null) return;
    final candidates = widget.controller.assignees;
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Pilih penanggung jawab', style: Theme.of(context).textTheme.titleMedium),
            ),
            ...candidates.map(
              (candidate) => ListTile(
                title: Text(candidate),
                trailing:
                    candidate == action.assignee ? const Icon(Icons.check, color: AppColors.primaryBlue) : null,
                onTap: () => Navigator.of(context).pop(candidate),
              ),
            ),
          ],
        ),
      ),
    );
    if (selected != null && selected.isNotEmpty && selected != action.assignee) {
      _updateAction(action.copyWith(assignee: selected));
    }
  }

  Future<void> _changeDueDate() async {
    final action = _currentAction;
    if (action == null) return;
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      initialDate: action.dueDate,
    );
    if (picked != null) {
      _updateAction(action.copyWith(dueDate: picked));
    }
  }

  Future<void> _addProgressNote() async {
    final action = _currentAction;
    if (action == null) return;
    final controller = TextEditingController();
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tambah Catatan Progres', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                minLines: 3,
                maxLines: 4,
                decoration: const InputDecoration(hintText: 'Catat progres / kendala terbaru...'),
              ),
              const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(controller.text.trim()),
                style: FilledButton.styleFrom(padding: _actionButtonPadding),
                child: const Text('Simpan Catatan'),
              ),
            ),
            ],
          ),
        ),
      ),
    );
    if (note != null && note.isNotEmpty) {
      final update = SupervisorActionUpdate(
        author: 'Supervisor Dina',
        note: note,
        createdAt: DateTime.now(),
      );
      _updateAction(action.copyWith(updates: [...action.updates, update]));
    }
  }

  Future<void> _sendBack() async {
    final action = _currentAction;
    if (action == null) return;
    final controller = TextEditingController();
    final note = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kembalikan ke In Progress'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Catatan alasan / revisi'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            style: FilledButton.styleFrom(padding: _actionButtonPadding),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
    if (note != null) {
      final update = SupervisorActionUpdate(
        author: 'Supervisor Dina',
        note: note.isEmpty ? 'Dikembalikan ke in progress.' : note,
        createdAt: DateTime.now(),
      );
      _updateAction(action.copyWith(status: ActionStatus.inProgress, updates: [...action.updates, update]));
    }
  }

  void _markClosed() {
    final action = _currentAction;
    if (action == null) return;
    final update = SupervisorActionUpdate(
      author: 'Supervisor Dina',
      note: 'Action diverifikasi dan ditutup.',
      createdAt: DateTime.now(),
    );
    _updateAction(
      action.copyWith(status: ActionStatus.closed, updates: [...action.updates, update]),
    );
  }

  void _markInProgress() {
    final action = _currentAction;
    if (action == null) return;
    final update = SupervisorActionUpdate(
      author: 'Supervisor Dina',
      note: 'Action diset ke in progress.',
      createdAt: DateTime.now(),
    );
    _updateAction(
      action.copyWith(status: ActionStatus.inProgress, updates: [...action.updates, update]),
    );
  }

  void _submitForVerification() {
    final action = _currentAction;
    if (action == null) return;
    final update = SupervisorActionUpdate(
      author: action.assignee,
      note: 'Menunggu verifikasi supervisor.',
      createdAt: DateTime.now(),
    );
    _updateAction(
      action.copyWith(status: ActionStatus.waitingVerification, updates: [...action.updates, update]),
    );
  }

  bool get _canNormalizeCheckpoint {
    final report = _currentReport;
    final allClosed = report.actionItems.every(
      (action) => action.status == ActionStatus.closed || action.status == ActionStatus.verified,
    );
    return allClosed && report.globalStatus != GlobalCheckpointStatus.normal;
  }

  void _normalizeCheckpoint() {
    widget.controller.updateGlobalStatus(_currentReport, GlobalCheckpointStatus.normal);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Global status disetel ke NORMAL.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final report = _currentReport;
        final action = _currentAction;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
              title: Text(
                action != null ? action.title : 'Action Detail',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ),
          body: action == null
              ? const Center(child: Text('Action item tidak ditemukan.'))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 140),
                  children: [
                    _CheckpointHeader(report: report),
                    const SizedBox(height: 16),
                    _ActionInfoCard(
                      action: action,
                      onStatusChanged: _changeStatus,
                      onReassign: _reassign,
                      onChangeDueDate: _changeDueDate,
                    ),
                    const SizedBox(height: 16),
                    _RelatedReportsSection(report: report, controller: widget.controller),
                    const SizedBox(height: 16),
                    _ProgressTimeline(action: action),
                    const SizedBox(height: 16),
                    _SupervisorActions(
                      action: action,
                      onSendBack: _sendBack,
                      onMarkClosed: _markClosed,
                      onSubmitVerification: _submitForVerification,
                      onStart: _markInProgress,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _addProgressNote,
                        icon: const Icon(Icons.note_add_outlined),
                        style: OutlinedButton.styleFrom(padding: _actionButtonPadding),
                        label: const Text('Tambah Catatan Progres'),
                      ),
                    ),
                    if (_canNormalizeCheckpoint) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _normalizeCheckpoint,
                          style: FilledButton.styleFrom(padding: _actionButtonPadding),
                          child: const Text('Tandai Checkpoint Normal'),
                        ),
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class _CheckpointHeader extends StatelessWidget {
  const _CheckpointHeader({required this.report});

  final SupervisorReport report;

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
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.report.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(color: AppColors.midnightBlue, fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      report.report.location,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppColors.slate),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _GlobalStatusBadge(status: report.globalStatus),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: _dailyStatusColor(report.dailyStatus).withOpacity(0.15),
                ),
                child: Text(
                  report.dailyStatus,
                  style: TextStyle(
                    color: _dailyStatusColor(report.dailyStatus),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => InspectorReportDetailPage(report: report.report),
                    ),
                  );
                },
                child: const Text('Lihat Laporan'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionInfoCard extends StatelessWidget {
  const _ActionInfoCard({
    required this.action,
    required this.onStatusChanged,
    required this.onReassign,
    required this.onChangeDueDate,
  });

  final SupervisorActionItem action;
  final ValueChanged<ActionStatus> onStatusChanged;
  final VoidCallback onReassign;
  final VoidCallback onChangeDueDate;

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
          Text('Action Item', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Text(
            action.title,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontWeight: FontWeight.w700, color: AppColors.midnightBlue),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            action.description,
            style:
                Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.midnightBlue),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _InfoChip(label: 'Priority', value: action.priority.label),
              _InfoChip(label: 'Due', value: '${action.dueDate.day}/${action.dueDate.month}'),
              _InfoChip(label: 'Assigned', value: action.assignee),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Status'),
              const SizedBox(width: 12),
              DropdownButton<ActionStatus>(
                value: action.status,
                onChanged: (value) {
                  if (value != null) onStatusChanged(value);
                },
                items: ActionStatus.values
                    .map(
                      (status) => DropdownMenuItem(
                        value: status,
                        child: Text(status.label),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: onReassign,
                icon: const Icon(Icons.swap_horiz),
                style: OutlinedButton.styleFrom(padding: _actionButtonPadding),
                label: const Text('Reassign'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: onChangeDueDate,
                icon: const Icon(Icons.event_outlined),
                style: OutlinedButton.styleFrom(padding: _actionButtonPadding),
                label: const Text('Ubah Due Date'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RelatedReportsSection extends StatelessWidget {
  const _RelatedReportsSection({required this.report, required this.controller});

  final SupervisorReport report;
  final SupervisorReportController controller;

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month';
  }

  @override
  Widget build(BuildContext context) {
    final related = controller.reports
        .where((item) => item.report.title == report.report.title)
        .toList()
      ..sort((a, b) => b.report.reportedAt.compareTo(a.report.reportedAt));
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Related Inspection Reports', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          if (related.isEmpty)
            Text('Belum ada riwayat lain.', style: Theme.of(context).textTheme.bodyMedium)
          else
            ...related.take(3).map(
              (item) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: _dailyStatusColor(item.dailyStatus).withOpacity(0.2),
                  child: Text(
                    item.dailyStatus.isEmpty ? '-' : item.dailyStatus[0],
                    style: TextStyle(color: _dailyStatusColor(item.dailyStatus)),
                  ),
                ),
                title: Text(
                  item.report.shift,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: 'Status ', style: TextStyle(color: AppColors.slate)),
                      TextSpan(
                        text: item.dailyStatus,
                        style: TextStyle(color: _dailyStatusColor(item.dailyStatus)),
                      ),
                      TextSpan(
                        text: ' • ${_formatDate(item.report.reportedAt)}',
                        style: const TextStyle(color: AppColors.slate),
                      ),
                    ],
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => InspectorReportDetailPage(report: item.report),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ProgressTimeline extends StatelessWidget {
  const _ProgressTimeline({required this.action});

  final SupervisorActionItem action;

  String _format(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month $hour:$minute';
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
          Text('Progress & Attachments', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          if (action.updates.isEmpty)
            Text(
              'Belum ada catatan progres.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.slate),
            )
          else
            ...action.updates.map(
              (update) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.timeline, size: 18, color: AppColors.primaryBlue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            update.author,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            update.note,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.midnightBlue),
                          ),
                          if (update.photoUrls.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 80,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemBuilder: (context, index) => ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: Image.network(update.photoUrls[index], fit: BoxFit.cover),
                                  ),
                                ),
                                separatorBuilder: (_, __) => const SizedBox(width: 10),
                                itemCount: update.photoUrls.length,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _format(update.createdAt),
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

class _SupervisorActions extends StatelessWidget {
  const _SupervisorActions({
    required this.action,
    required this.onSendBack,
    required this.onMarkClosed,
    required this.onSubmitVerification,
    required this.onStart,
  });

  final SupervisorActionItem action;
  final VoidCallback onSendBack;
  final VoidCallback onMarkClosed;
  final VoidCallback onSubmitVerification;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    Widget content;
    switch (action.status) {
      case ActionStatus.open:
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mulai pengerjaan untuk menandai action sebagai In Progress.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onStart,
              style: FilledButton.styleFrom(padding: _actionButtonPadding),
              child: const Text('Tandai In Progress'),
            ),
          ],
        );
        break;
      case ActionStatus.inProgress:
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Action sedang berjalan. Kirim untuk verifikasi ketika selesai.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onSubmitVerification,
              style: FilledButton.styleFrom(padding: _actionButtonPadding),
              child: const Text('Kirim untuk Verifikasi'),
            ),
          ],
        );
        break;
      case ActionStatus.waitingVerification:
      case ActionStatus.completed:
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Review bukti perbaikan sebelum menutup action.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onMarkClosed,
              style: FilledButton.styleFrom(padding: _actionButtonPadding),
              child: const Text('Mark as Verified & Closed'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: onSendBack,
              style: OutlinedButton.styleFrom(padding: _actionButtonPadding),
              child: const Text('Kembalikan ke In Progress'),
            ),
          ],
        );
        break;
      case ActionStatus.verified:
      case ActionStatus.closed:
        content = const Text('Action telah diverifikasi dan ditutup.');
        break;
    }
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Supervisor Actions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }
}

class _GlobalStatusBadge extends StatelessWidget {
  const _GlobalStatusBadge({required this.status});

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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: _color.withOpacity(0.15),
      ),
      child: Text(
        status.label,
        style: TextStyle(color: _color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFFF1F5F9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.slate, fontWeight: FontWeight.w500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.midnightBlue, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
