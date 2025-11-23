import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../inspector/application/inspector_report.dart';
import '../../../inspector/presentation/pages/inspector_report_detail_page.dart';
import '../../application/supervisor_report.dart';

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
  bool _isVerifying = false;
  bool _isAssigning = false;

  @override
  void initState() {
    super.initState();
    _reportId = widget.report.report.id;
  }

  SupervisorReport get _currentReport {
    return widget.controller.reports.firstWhere(
      (report) => report.report.id == _reportId,
      orElse: () => widget.report,
    );
  }

  bool _shouldAllowAction(SupervisorReport report) {
    final normalized = report.report.statusLabel.toLowerCase().replaceAll('-', '');
    return normalized.contains('risk') || normalized.contains('danger');
  }

  Future<void> _startCreateAction(SupervisorReport current) async {
    final draft = await showModalBottomSheet<_NewActionDraft>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _CreateActionSheet(
        parent: current,
        assignees: widget.controller.assignees,
      ),
    );
    if (draft == null || !mounted) return;

    setState(() => _isAssigning = true);
    try {
      final action = await widget.controller.createAction(
        report: current,
        title: draft.title,
        description: draft.description,
        priority: draft.priority,
        dueDate: draft.dueDate,
        assignee: draft.assignee,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Action item berhasil dibuat.')),
        );
      }
      if (action != null && mounted) {
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => ActionDetailSheet(
            report: current,
            action: action,
            controller: widget.controller,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat action: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAssigning = false);
      }
    }
  }

  Future<void> _startVerification(SupervisorReport current) async {
    final result = await showModalBottomSheet<_VerificationResult>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _VerifyReportSheet(
        statusLabel: current.report.statusLabel,
      ),
    );
    if (result == null || !mounted) return;

    setState(() => _isVerifying = true);
    try {
      await widget.controller.submitReview(
        report: current,
        decision: result.decision,
        notes: result.notes,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verifikasi tersimpan.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan verifikasi: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final report = _currentReport;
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
              if (report.globalStatus != GlobalCheckpointStatus.normal) ...[
                _GlobalStatusCard(status: report.globalStatus),
                const SizedBox(height: 16),
              ],
              _CheckpointCard(report: report),
              const SizedBox(height: 16),
              _PhotoSection(photoUrls: report.report.photoUrls),
              const SizedBox(height: 16),
              _DescriptionCard(description: report.report.description),
              const SizedBox(height: 16),
              _VerificationSummary(report: report),
              const SizedBox(height: 16),
              _InspectorInfo(report: report.report),
              const SizedBox(height: 16),
              _ActionOverview(report: report, controller: widget.controller),
              const SizedBox(height: 16),
              _ReviewTimeline(comments: report.comments),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_shouldAllowAction(report))
                    SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: _isAssigning ? null : () => _startCreateAction(report),
                        icon: const Icon(Icons.playlist_add_circle_outlined),
                        style: OutlinedButton.styleFrom(padding: _detailButtonPadding),
                        label: Text(_isAssigning ? 'Creating...' : 'Create Action Item'),
                      ),
                    ),
                  if (_shouldAllowAction(report)) const SizedBox(height: 12),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _isVerifying ? null : () => _startVerification(report),
                      style: FilledButton.styleFrom(padding: _detailButtonPadding),
                      child: Text(_isVerifying ? 'Saving...' : 'Verify Report'),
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

class _VerificationSummary extends StatelessWidget {
  const _VerificationSummary({required this.report});

  final SupervisorReport report;

  @override
  Widget build(BuildContext context) {
    final verificationLabel = report.report.verificationLabel ?? 'Belum diverifikasi';
    final verificationColor = report.report.verificationColor ?? 0xFF95A5A6;
    final source = report.report.verificationSource;
    final autoVerified = report.report.autoVerifiedAt;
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
            'Status Verifikasi',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Color(verificationColor).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.verified, color: Color(verificationColor)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      verificationLabel,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: AppColors.midnightBlue, fontWeight: FontWeight.w700),
                    ),
                    if (source != null && source.isNotEmpty)
                      Text(
                        'Sumber: $source',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.slate),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (autoVerified != null) ...[
            const SizedBox(height: 10),
            Text(
              'Auto verified at ${_formatDate(autoVerified)} WIB',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.slate),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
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
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _PriorityChip(priority: action.priority),
                          _InfoChip(
                            icon: Icons.calendar_today,
                            text: 'Due ${action.dueDate.day}/${action.dueDate.month}',
                          ),
                          _InfoChip(
                            icon: Icons.person_outline,
                            text: action.assignee,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => ActionDetailSheet(
                              report: report,
                              action: action,
                              controller: controller,
                            ),
                          ),
                          child: const Text('Lihat Detail'),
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

class _ReviewTimeline extends StatelessWidget {
  const _ReviewTimeline({required this.comments});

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
            'Riwayat Verifikasi',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (comments.isEmpty)
            Text(
              'Belum ada verifikasi dari supervisor.',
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
                    const Icon(Icons.verified_user, size: 16, color: AppColors.primaryBlue),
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
                            '${comment.decision.toUpperCase()} • ${comment.note}',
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

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({required this.priority});

  final ActionPriority priority;

  @override
  Widget build(BuildContext context) {
    final color = _priorityColor(priority);
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.6)),
        boxShadow: const [
          BoxShadow(color: Color(0x0F000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            priority.label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE0E6F2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.midnightBlue),
          const SizedBox(width: 6),
          Text(
            text,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.midnightBlue, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

Color _priorityColor(ActionPriority priority) {
  switch (priority) {
    case ActionPriority.high:
      return AppColors.dangerRed;
    case ActionPriority.medium:
      return AppColors.primaryBlue;
    case ActionPriority.low:
      return AppColors.safeGreen;
  }
}

class ActionDetailSheet extends StatelessWidget {
  const ActionDetailSheet({
    required this.report,
    required this.action,
    required this.controller,
  });

  final SupervisorReport report;
  final SupervisorActionItem action;
  final SupervisorReportController controller;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              action.title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              action.description,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.midnightBlue),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _ActionStatusPill(status: action.status),
                const SizedBox(width: 12),
                _PriorityChip(priority: action.priority),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Delete Action'),
                            content: const Text(
                              'Are you sure you want to delete this action item?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(false),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.of(context).pop(true),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                        if (confirm != true) return;
                        await controller.deleteAction(actionTaskId: int.parse(action.id));
                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Action item deleted.')),
                          );
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        side: BorderSide.none,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      label: const Text('Close'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _InfoChip(icon: Icons.calendar_today, text: 'Due ${action.dueDate.day}/${action.dueDate.month}/${action.dueDate.year}'),
                _InfoChip(icon: Icons.person_outline, text: action.assignee),
              ],
            ),
            if (action.updates.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Update Progres',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 10),
              ...action.updates.map(
                (update) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.subdirectory_arrow_right, color: AppColors.primaryBlue),
                  title: Text(update.note),
                  subtitle: Text(
                    '${update.author} • ${update.createdAt.day}/${update.createdAt.month} ${update.createdAt.hour.toString().padLeft(2, '0')}:${update.createdAt.minute.toString().padLeft(2, '0')}',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _VerificationResult {
  const _VerificationResult({required this.decision, this.notes});

  final String decision;
  final String? notes;
}

class _VerifyReportSheet extends StatefulWidget {
  const _VerifyReportSheet({required this.statusLabel});

  final String statusLabel;

  @override
  State<_VerifyReportSheet> createState() => _VerifyReportSheetState();
}

class _VerifyReportSheetState extends State<_VerifyReportSheet> {
  final TextEditingController _notesController = TextEditingController();
  String _decision = 'needs_action';

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Verifikasi Laporan',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Temuan: ${widget.statusLabel}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.slate),
            ),
            const SizedBox(height: 16),
            ...[
              ('approved', 'Approved'),
              ('needs_action', 'Needs Action'),
              ('rejected', 'Rejected'),
            ].map(
              (option) => RadioListTile<String>(
                value: option.$1,
                groupValue: _decision,
                onChanged: (value) => setState(() => _decision = value ?? _decision),
                title: Text(option.$2),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              minLines: 3,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Tambahkan instruksi atau tindak lanjut...',
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(
                  _VerificationResult(
                    decision: _decision,
                    notes: _notesController.text.trim(),
                  ),
                ),
                style: FilledButton.styleFrom(padding: _detailButtonPadding),
                child: const Text('Simpan Verifikasi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewActionDraft {
  const _NewActionDraft({
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDate,
    this.assignee,
  });

  final String title;
  final String description;
  final ActionPriority priority;
  final DateTime dueDate;
  final SupervisorActionAssignee? assignee;
}

class _CreateActionSheet extends StatefulWidget {
  const _CreateActionSheet({required this.parent, required this.assignees});

  final SupervisorReport parent;
  final List<SupervisorActionAssignee> assignees;

  @override
  State<_CreateActionSheet> createState() => _CreateActionSheetState();
}

class _CreateActionSheetState extends State<_CreateActionSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  ActionPriority _priority = ActionPriority.high;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 2));
  SupervisorActionAssignee? _selectedAssignee;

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
    if (title.isEmpty || desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi judul dan deskripsi action item.')),
      );
      return;
    }
    final draft = _NewActionDraft(
      title: title,
      description: desc,
      dueDate: _dueDate,
      priority: _priority,
      assignee: _selectedAssignee,
    );
    Navigator.of(context).pop(draft);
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
            DropdownButtonFormField<SupervisorActionAssignee?>(
              decoration: InputDecoration(
                labelText: widget.assignees.isEmpty ? 'Tidak ada tim tersedia' : 'Ditugaskan ke',
              ),
              value: _selectedAssignee,
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('Belum ditentukan'),
                ),
                ...widget.assignees.map(
                  (assignee) => DropdownMenuItem(
                    value: assignee,
                    child: Text(assignee.label),
                  ),
                ),
              ],
              onChanged: widget.assignees.isEmpty ? null : (value) => setState(() => _selectedAssignee = value),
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
                onPressed: widget.assignees.isEmpty && _selectedAssignee == null
                    ? null
                    : _submit,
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
