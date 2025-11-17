import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../inspector/presentation/pages/inspector_report_detail_page.dart';
import '../../application/supervisor_report.dart';
import '../../../auth/presentation/pages/login_page.dart';
import 'supervisor_report_detail_page.dart';

class SupervisorHomePage extends StatefulWidget {
  const SupervisorHomePage({super.key});

  @override
  State<SupervisorHomePage> createState() => _SupervisorHomePageState();
}

class _SupervisorHomePageState extends State<SupervisorHomePage> {
  final SupervisorReportController _controller = SupervisorReportController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, Supervisor',
              style: TextStyle(color: AppColors.slate, fontSize: 14),
            ),
            Text(
              'Dashboard Pengawasan',
              style: TextStyle(
                color: AppColors.midnightBlue,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
            color: AppColors.midnightBlue,
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => _buildBody(_controller.reports),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primaryBlue.withOpacity(0.12),
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article_rounded),
            label: 'Report',
          ),
          NavigationDestination(
            icon: Icon(Icons.playlist_add_check_outlined),
            selectedIcon: Icon(Icons.playlist_add_check_rounded),
            label: 'Action',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildBody(List<SupervisorReport> reports) {
    switch (_currentIndex) {
      case 1:
        return _ReportListView(reports: reports, controller: _controller);
      case 2:
        return _ActionBoard(reports: reports);
      case 3:
        return const _SupervisorProfile();
      default:
        return _HomeDashboard(reports: reports, controller: _controller);
    }
  }
}

class _HomeDashboard extends StatelessWidget {
  const _HomeDashboard({required this.reports, required this.controller});

  final List<SupervisorReport> reports;
  final SupervisorReportController controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _SummaryCard(reports: reports),
        const SizedBox(height: 20),
        Text(
          'Laporan terbaru',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ...reports.take(2).map(
          (report) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _ReportReviewCard(report: report, controller: controller),
          ),
        ),
      ],
    );
  }
}

class _ReportListView extends StatefulWidget {
  const _ReportListView({required this.reports, required this.controller});

  final List<SupervisorReport> reports;
  final SupervisorReportController controller;

  @override
  State<_ReportListView> createState() => _ReportListViewState();
}

class _ReportListViewState extends State<_ReportListView> {
  DateTimeRange? _selectedRange;

  List<SupervisorReport> get _filteredReports {
    final range = _selectedRange;
    if (range == null) return widget.reports;
    final start = DateTime(range.start.year, range.start.month, range.start.day);
    final end =
        DateTime(range.end.year, range.end.month, range.end.day, 23, 59, 59, 999);
    return widget.reports
        .where((report) =>
            !report.report.reportedAt.isBefore(start) && !report.report.reportedAt.isAfter(end))
        .toList();
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final initial = _selectedRange ??
        DateTimeRange(
          start: now.subtract(const Duration(days: 7)),
          end: now,
        );
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
      initialDateRange: initial,
      helpText: 'Filter laporan',
      saveText: 'Terapkan',
    );
    if (picked != null) {
      setState(() => _selectedRange = picked);
    }
  }

  void _clearFilter() => setState(() => _selectedRange = null);

  String get _rangeLabel {
    if (_selectedRange == null) return 'Semua tanggal';
    final start = _formatDate(_selectedRange!.start);
    final end = _formatDate(_selectedRange!.end);
    return '$start - $end';
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  @override
  Widget build(BuildContext context) {
    final reports = _filteredReports;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: reports.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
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
                    const Text(
                      'Filter Tanggal',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.midnightBlue,
                      ),
                    ),
                    const Spacer(),
                    if (_selectedRange != null)
                      TextButton(
                        onPressed: _clearFilter,
                        child: const Text('Reset'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilterChip(
                      label: Text(
                        _rangeLabel,
                        style: const TextStyle(color: AppColors.midnightBlue),
                      ),
                      selected: _selectedRange != null,
                      onSelected: (_) => _pickRange(),
                    ),
                    OutlinedButton.icon(
                      onPressed: _pickRange,
                      icon: const Icon(Icons.calendar_today_rounded),
                      label: const Text('Pilih rentang'),
                    ),
                  ],
                ),
              ],
            ),
          );
        }
        final report = reports[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _ReportReviewCard(report: report, controller: widget.controller),
        );
      },
    );
  }
}

class _ActionBoard extends StatelessWidget {
  const _ActionBoard({required this.reports});

  final List<SupervisorReport> reports;

  List<SupervisorActionItem> get _allActions => reports
      .expand(
        (report) => [
          ...report.pendingActions,
          ...report.completedActions,
        ],
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    final actions = _allActions;
    final pending =
        actions.where((action) => action.status == ActionStatus.pending).toList();
    final inProgress =
        actions.where((action) => action.status == ActionStatus.inProgress).toList();
    final completed =
        actions.where((action) => action.status == ActionStatus.completed).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _ActionColumn(title: 'Pending', actions: pending),
        const SizedBox(height: 16),
        _ActionColumn(title: 'Sedang Dikerjakan', actions: inProgress),
        const SizedBox(height: 16),
        _ActionColumn(title: 'Selesai', actions: completed),
      ],
    );
  }
}

class _ActionColumn extends StatelessWidget {
  const _ActionColumn({required this.title, required this.actions});

  final String title;
  final List<SupervisorActionItem> actions;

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
          const SizedBox(height: 8),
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
                padding: const EdgeInsets.symmetric(vertical: 8),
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
                    const SizedBox(width: 12),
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
    return '$day/$month';
  }
}

class _SupervisorProfile extends StatelessWidget {
  const _SupervisorProfile();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 48,
                backgroundImage: NetworkImage('https://picsum.photos/seed/super/200'),
              ),
              const SizedBox(height: 14),
              Text(
                'Supervisor Dina',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.midnightBlue,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Divisi Keselamatan Area Utara',
                style:
                    Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kontak & Shift',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              const _ProfileRow(label: 'Email', value: 'dina.supervisor@timah.co.id'),
              const SizedBox(height: 8),
              const _ProfileRow(label: 'Telepon', value: '+62 811-9000-123'),
              const SizedBox(height: 8),
              const _ProfileRow(label: 'Shift', value: 'Shift Siang • 14:00-22:00'),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => _handleLogout(context),
            icon: const Icon(Icons.logout_rounded, color: AppColors.dangerRed),
            label: const Text(
              'Keluar',
              style: TextStyle(color: AppColors.dangerRed),
            ),
          ),
        ),
      ],
    );
  }

  void _handleLogout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Pastikan semua perubahan telah disimpan sebelum keluar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.dangerRed),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (_) => false,
      );
    }
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style:
                Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.midnightBlue, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.reports});

  final List<SupervisorReport> reports;

  @override
  Widget build(BuildContext context) {
    final awaitingReview = reports.length;
    final pendingAction =
        reports.where((report) => report.pendingActions.isNotEmpty).length;
    final completedActions = reports
        .map((report) => report.completedActions.length)
        .fold<int>(0, (prev, value) => prev + value);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _SummaryTile(
            title: 'Review Aktif',
            value: awaitingReview.toString(),
            icon: Icons.assignment_outlined,
            color: AppColors.primaryBlue,
          ),
          const SizedBox(width: 12),
          _SummaryTile(
            title: 'Aksi Pending',
            value: pendingAction.toString(),
            icon: Icons.pending_actions_outlined,
            color: AppColors.safetyAmber,
          ),
          const SizedBox(width: 12),
          _SummaryTile(
            title: 'Aksi Selesai',
            value: completedActions.toString(),
            icon: Icons.verified_outlined,
            color: AppColors.safeGreen,
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: color.withOpacity(0.1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.midnightBlue,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportReviewCard extends StatelessWidget {
  const _ReportReviewCard({required this.report, required this.controller});

  final SupervisorReport report;
  final SupervisorReportController controller;

  @override
  Widget build(BuildContext context) {
    final inspectorReport = report.report;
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
              Expanded(
                child: Text(
                  inspectorReport.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              _StatusBadge(statusLabel: report.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${inspectorReport.location} • ${inspectorReport.shift}',
            style:
                Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
          ),
          const SizedBox(height: 12),
          _ActionList(actions: report.pendingActions, title: 'Tindakan Pending'),
          const SizedBox(height: 12),
          _ActionList(actions: report.completedActions, title: 'Tindakan Selesai'),
          const SizedBox(height: 12),
          _CommentList(comments: report.comments),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              InspectorReportDetailPage(report: inspectorReport),
                        ),
                      );
                    },
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('Lihat Laporan'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SupervisorReportDetailPage(
                            report: report,
                            controller: controller,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.manage_accounts),
                    label: const Text('Kelola Laporan'),
                  ),
                ),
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
    if (actions.isEmpty) {
      return Text(
        '$title: tidak ada.',
        style:
            Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.midnightBlue,
              ),
        ),
        const SizedBox(height: 6),
        ...actions.map(
          (action) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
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
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(action.title, style: Theme.of(context).textTheme.bodyMedium),
                      Text(
                        '${action.assignee} • batas ${_formatDate(action.dueDate)}',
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
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month';
  }
}

class _CommentList extends StatelessWidget {
  const _CommentList({required this.comments});

  final List<SupervisorComment> comments;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFFF8FAFD),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Komentar Supervisor',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.midnightBlue,
                ),
          ),
          const SizedBox(height: 8),
          if (comments.isEmpty)
            Text(
              'Belum ada komentar.',
              style:
                  Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.slate),
            )
          else
            ...comments.map(
              (comment) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.comment, size: 16, color: AppColors.primaryBlue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            comment.author,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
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

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m lalu';
    if (diff.inHours < 24) return '${diff.inHours}j lalu';
    return '${diff.inDays}h lalu';
  }
}
