import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../inspector/presentation/pages/inspector_report_detail_page.dart';
import '../../application/supervisor_report.dart';
import 'supervisor_report_detail_page.dart';

const EdgeInsets _buttonPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);

Color _dailyStatusColor(String status) {
  final normalized = status.toLowerCase().replaceAll('-', '').replaceAll(' ', '');
  if (normalized.contains('safe')) return AppColors.safeGreen;
  if (normalized.contains('danger')) return AppColors.dangerRed;
  if (normalized.contains('repair')) return AppColors.primaryBlue;
  if (normalized.contains('risk')) return AppColors.safetyAmber;
  return AppColors.midnightBlue;
}

class SupervisorHomePage extends StatefulWidget {
  const SupervisorHomePage({super.key});

  @override
  State<SupervisorHomePage> createState() => _SupervisorHomePageState();
}

class _SupervisorHomePageState extends State<SupervisorHomePage> {
  late final SupervisorReportController _controller;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = SupervisorReportController(api: AppDependencies.api);
    _controller.refreshReports();
    _controller.refreshAssignees();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Home', 'Riwayat Laporan', 'Action Items', 'Profil Supervisor'];
    final subtitles = [
      'Monitor laporan harian dan checkpoint kritis',
      'Telusuri riwayat laporan lintas tanggal',
      'Pantau progres tindakan perbaikan',
      'Kelola preferensi akun dan keamanan',
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titles[_currentIndex],
              style: const TextStyle(
                color: AppColors.midnightBlue,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitles[_currentIndex],
              style: const TextStyle(color: AppColors.slate, fontSize: 12),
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
          builder: (context, _) {
            if (_controller.isLoading && _controller.reports.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (_controller.error != null && _controller.reports.isEmpty) {
              return _SupervisorErrorState(
                error: _controller.error.toString(),
                onRetry: _controller.refreshReports,
              );
            }
            final content = _buildBody(_controller.reports);
            return RefreshIndicator(
              onRefresh: _controller.refreshReports,
              child: content,
            );
          },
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
        return _ReportHistoryTab(reports: reports, controller: _controller);
      case 2:
        return _ActionBoardTab(reports: reports, controller: _controller);
      case 3:
        return const _SupervisorProfileTab();
      default:
        return _SupervisorHomeTab(reports: reports, controller: _controller);
    }
  }
}

class _SupervisorHomeTab extends StatelessWidget {
  const _SupervisorHomeTab({required this.reports, required this.controller});

  final List<SupervisorReport> reports;
  final SupervisorReportController controller;

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  Map<String, int> _buildSummary(List<SupervisorReport> todays) {
    final safe = todays.where((report) => _normalize(report.dailyStatus) == 'safe').length;
    final atRisk = todays.where((report) => _normalize(report.dailyStatus) == 'at_risk').length;
    final danger = todays.where((report) => _normalize(report.dailyStatus) == 'dangerous').length;
    return {
      'total': todays.length,
      'safe': safe,
      'atRisk': atRisk,
      'danger': danger,
    };
  }

  String _normalize(String status) {
    return status.toLowerCase().replaceAll('-', '_');
  }

  @override
  Widget build(BuildContext context) {
    final todays = reports.where((report) => _isToday(report.report.reportedAt)).toList();
    final summary = _buildSummary(todays);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _TodayOverviewCard(summary: summary),
        const SizedBox(height: 24),
        Row(
          children: [
            Text(
              'Laporan Hari Ini',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            if (todays.isNotEmpty)
              Text(
                '${todays.length} laporan',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.slate),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (todays.isEmpty)
          const _EmptyState(
            message:
                'Belum ada laporan masuk hari ini. Pantau tab Report untuk riwayat selengkapnya.',
          )
        else
          ...todays.map(
            (report) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _SupervisorReportCard(
                report: report,
                controller: controller,
              ),
            ),
          ),
      ],
    );
  }
}

class _SupervisorErrorState extends StatelessWidget {
  const _SupervisorErrorState({required this.error, required this.onRetry});

  final String error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.dangerRed),
            const SizedBox(height: 12),
            Text(
              'Gagal memuat data supervisor',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.slate),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(padding: _buttonPadding),
              child: const Text('Muat ulang'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupervisedReportHeader extends StatelessWidget {
  const _SupervisedReportHeader({required this.report});

  final SupervisorReport report;

  @override
  Widget build(BuildContext context) {
    final inspector = report.report.inspectorName;
    final time = TimeOfDay.fromDateTime(report.report.reportedAt);
    final formattedTime = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} WIB';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          report.report.title,
          style: Theme.of(context).textTheme.titleMedium,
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
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _DailyStatusChip(status: report.dailyStatus),
            if (report.globalStatus != GlobalCheckpointStatus.normal)
              _GlobalStatusBadge(status: report.globalStatus),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.person_outline, size: 16, color: AppColors.slate),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                inspector,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.slate),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.schedule_rounded, size: 16, color: AppColors.slate),
            const SizedBox(width: 6),
            Text(
              formattedTime,
              style:
                  Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.slate),
            ),
          ],
        ),
      ],
    );
  }
}

class _SupervisorReportCard extends StatelessWidget {
  const _SupervisorReportCard({required this.report, required this.controller});

  final SupervisorReport report;
  final SupervisorReportController controller;

  @override
  Widget build(BuildContext context) {
    final photo = report.report.photoUrls.isNotEmpty ? report.report.photoUrls.first : null;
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
              _SupervisedReportHeader(report: report),
          const SizedBox(height: 16),
          if (photo != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(photo, fit: BoxFit.cover),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => InspectorReportDetailPage(report: report.report),
                      ),
                    );
                  },
                  icon: const Icon(Icons.visibility_outlined),
                  style: OutlinedButton.styleFrom(padding: _buttonPadding),
                  label: const Text('Detail Laporan'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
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
                  style: FilledButton.styleFrom(padding: _buttonPadding),
                  label: const Text('Kelola'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TodayOverviewCard extends StatelessWidget {
  const _TodayOverviewCard({required this.summary});

  final Map<String, int> summary;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _SummaryTile(
        label: 'Total Inspeksi',
        value: summary['total'] ?? 0,
        color: AppColors.primaryBlue,
        icon: Icons.assignment_outlined,
      ),
      _SummaryTile(
        label: 'SAFE',
        value: summary['safe'] ?? 0,
        color: AppColors.safeGreen,
        icon: Icons.shield_moon_outlined,
      ),
      _SummaryTile(
        label: 'AT-RISK',
        value: summary['atRisk'] ?? 0,
        color: AppColors.safetyAmber,
        icon: Icons.warning_amber_rounded,
      ),
      _SummaryTile(
        label: 'DANGEROUS',
        value: summary['danger'] ?? 0,
        color: AppColors.dangerRed,
        icon: Icons.dangerous_outlined,
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = (constraints.maxWidth - 16) / 2;
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: tiles
                .map((tile) => SizedBox(
                      width: itemWidth,
                      child: tile,
                    ))
                .toList(),
          );
        },
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final int value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: color.withOpacity(0.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(
            value.toString(),
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700, color: AppColors.midnightBlue),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.slate),
          ),
        ],
      ),
    );
  }
}

class _ReportHistoryTab extends StatefulWidget {
  const _ReportHistoryTab({required this.reports, required this.controller});

  final List<SupervisorReport> reports;
  final SupervisorReportController controller;

  @override
  State<_ReportHistoryTab> createState() => _ReportHistoryTabState();
}

class _ReportHistoryTabState extends State<_ReportHistoryTab> {
  DateTimeRange? _range;
  String? _area;
  String? _checkpoint;
  String? _status;

  bool _isTodayRange(DateTimeRange range) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return range.start.isAtSameMomentAs(start) && range.end.isAtSameMomentAs(end);
  }

  bool _isLast7Days(DateTimeRange range) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return range.start.isAtSameMomentAs(start) && range.end.isAtSameMomentAs(end);
  }

  List<SupervisorReport> get _filtered {
    Iterable<SupervisorReport> result = widget.reports;
    if (_range != null) {
      final start = DateTime(_range!.start.year, _range!.start.month, _range!.start.day);
      final end = DateTime(_range!.end.year, _range!.end.month, _range!.end.day, 23, 59, 59);
      result = result.where(
        (report) => !report.report.reportedAt.isBefore(start) && !report.report.reportedAt.isAfter(end),
      );
    }
    if (_area != null && _area!.isNotEmpty) {
      result = result.where((report) => report.report.location == _area);
    }
    if (_checkpoint != null && _checkpoint!.isNotEmpty) {
      result = result.where((report) => report.report.title == _checkpoint);
    }
    if (_status != null && _status!.isNotEmpty) {
      result = result.where((report) => report.dailyStatus == _status);
    }
    return result.toList()
      ..sort((a, b) => b.report.reportedAt.compareTo(a.report.reportedAt));
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _range ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 7)),
            end: now,
          ),
      helpText: 'Pilih rentang tanggal',
    );
    if (picked != null) {
      setState(() => _range = picked);
    }
  }

  void _setToday() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    setState(() => _range = DateTimeRange(start: start, end: end));
  }

  void _setLast7Days() {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
    setState(() => _range = DateTimeRange(start: start, end: end));
  }

  void _clearFilters() {
    setState(() {
      _range = null;
      _area = null;
      _checkpoint = null;
      _status = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final areas = widget.reports.map((report) => report.report.location).toSet().toList();
    final checkpoints = widget.reports.map((report) => report.report.title).toSet().toList();
    final statuses = widget.reports.map((report) => report.dailyStatus).toSet().toList();
    final filtered = _filtered;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Container(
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
                    'Filter Laporan',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.midnightBlue,
                    ),
                  ),
                  const Spacer(),
                  TextButton(onPressed: _clearFilters, child: const Text('Reset')),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  ChoiceChip(
                    label: const Text('Hari ini'),
                    selected: _range != null && _isTodayRange(_range!),
                    onSelected: (_) => _setToday(),
                    selectedColor: AppColors.primaryBlue,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.primaryBlue),
                    labelStyle: TextStyle(
                      color: _range != null && _isTodayRange(_range!)
                          ? Colors.white
                          : AppColors.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('7 Hari'),
                    selected: _range != null && _isLast7Days(_range!),
                    onSelected: (_) => _setLast7Days(),
                    selectedColor: AppColors.primaryBlue,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.primaryBlue),
                    labelStyle: TextStyle(
                      color: _range != null && _isLast7Days(_range!)
                          ? Colors.white
                          : AppColors.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  ChoiceChip(
                    label: Text(_range == null
                        ? 'Semua tanggal'
                        : '${_range!.start.day}/${_range!.start.month} - ${_range!.end.day}/${_range!.end.month}'),
                    selected: _range != null,
                    onSelected: (_) => _pickRange(),
                    selectedColor: AppColors.primaryBlue,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.primaryBlue),
                    labelStyle: TextStyle(
                      color: _range != null ? Colors.white : AppColors.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Area'),
                value: _area,
                items: areas
                    .map((area) => DropdownMenuItem(value: area, child: Text(area)))
                    .toList(),
                onChanged: (value) => setState(() => _area = value),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Checkpoint'),
                value: _checkpoint,
                items: checkpoints
                    .map((checkpoint) => DropdownMenuItem(value: checkpoint, child: Text(checkpoint)))
                    .toList(),
                onChanged: (value) => setState(() => _checkpoint = value),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Status Harian'),
                value: _status,
                items: statuses
                    .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                    .toList(),
                onChanged: (value) => setState(() => _status = value),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (filtered.isEmpty)
          const _EmptyState(message: 'Tidak ada laporan sesuai filter.')
        else
          ...filtered.map(
            (report) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _ReportHistoryCard(
                report: report,
                controller: widget.controller,
              ),
            ),
          ),
      ],
    );
  }
}

class _ReportHistoryCard extends StatelessWidget {
  const _ReportHistoryCard({required this.report, required this.controller});

  final SupervisorReport report;
  final SupervisorReportController controller;

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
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
          Row(
            children: [
              Text(
                _formatDate(report.report.reportedAt),
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.slate, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              if (report.globalStatus != GlobalCheckpointStatus.normal)
                _GlobalStatusBadge(status: report.globalStatus),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            report.report.title,
            style: Theme.of(context).textTheme.titleMedium,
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
          const SizedBox(height: 12),
          Row(
            children: [
              _DailyStatusChip(status: report.dailyStatus),
              const Spacer(),
              Text(
                '${report.actionItems.length} action item',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.midnightBlue),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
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
                  style: OutlinedButton.styleFrom(padding: _buttonPadding),
                  child: const Text('Detail Supervisor'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => InspectorReportDetailPage(report: report.report),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(padding: _buttonPadding),
                  child: const Text('Data Inspektor'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionBoardTab extends StatefulWidget {
  const _ActionBoardTab({required this.reports, required this.controller});

  final List<SupervisorReport> reports;
  final SupervisorReportController controller;

  @override
  State<_ActionBoardTab> createState() => _ActionBoardTabState();
}

class _ActionBoardTabState extends State<_ActionBoardTab> {
  int _segment = 0;

  static const _filters = [
    _ActionFilter(label: 'Open', statuses: {ActionStatus.open}),
    _ActionFilter(label: 'In Progress', statuses: {ActionStatus.inProgress}),
    _ActionFilter(
      label: 'Waiting Verification',
      statuses: {ActionStatus.waitingVerification, ActionStatus.completed},
    ),
    _ActionFilter(label: 'Closed', statuses: {ActionStatus.verified, ActionStatus.closed}),
  ];

  Set<ActionStatus> get _selectedStatuses {
    return _filters[_segment].statuses;
  }

  List<_ActionContext> get _contexts {
    return widget.reports
        .expand((report) => report.actionItems.map((action) => _ActionContext(report: report, action: action)))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _contexts
        .where((context) => _selectedStatuses.contains(context.action.status))
        .toList()
      ..sort((a, b) => a.action.dueDate.compareTo(b.action.dueDate));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: List.generate(_filters.length, (index) {
              final filter = _filters[index];
              final selected = _segment == index;
              return Padding(
                padding: EdgeInsets.only(right: index == _filters.length - 1 ? 0 : 12),
                child: ChoiceChip(
                  label: Text(filter.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _segment = index),
                  selectedColor: AppColors.primaryBlue,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.primaryBlue),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 20),
        if (filtered.isEmpty)
          const _EmptyState(message: 'Tidak ada action item pada status ini.')
        else
          ...filtered.map(
            (actionCtx) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _ActionListTile(
                context: actionCtx,
                controller: widget.controller,
              ),
            ),
          ),
      ],
    );
  }
}

class _ActionContext {
  const _ActionContext({required this.report, required this.action});

  final SupervisorReport report;
  final SupervisorActionItem action;
}

class _ActionFilter {
  const _ActionFilter({required this.label, required this.statuses});

  final String label;
  final Set<ActionStatus> statuses;
}

class _ActionListTile extends StatelessWidget {
  const _ActionListTile({required this.context, required this.controller});

  final _ActionContext context;
  final SupervisorReportController controller;

  Color _priorityColor(ActionPriority priority) {
    switch (priority) {
      case ActionPriority.high:
        return AppColors.safetyAmber;
      case ActionPriority.medium:
        return AppColors.primaryBlue;
      case ActionPriority.low:
        return AppColors.safeGreen;
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month';
  }

  @override
  Widget build(BuildContext contextWidget) {
    final action = context.action;
    final report = context.report;
    final color = _priorityColor(action.priority);
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => showModalBottomSheet<void>(
        context: contextWidget,
        isScrollControlled: true,
        builder: (_) => ActionDetailSheet(
          report: context.report,
          action: action,
          controller: controller,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.report.title,
                        style: Theme.of(contextWidget).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        report.report.location,
                        style: Theme.of(contextWidget)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.slate),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (report.globalStatus != GlobalCheckpointStatus.normal)
                  _GlobalStatusBadge(status: report.globalStatus),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              action.title,
              style: Theme.of(contextWidget)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: color.withOpacity(0.14),
                  ),
                  child: Text(
                    action.priority.label,
                    style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
                  ),
                ),
                _ActionStatusPill(status: action.status),
                Text(
                  'Jatuh tempo ${_formatDate(action.dueDate)}',
                  style: Theme.of(contextWidget)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.midnightBlue),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SupervisorProfileTab extends StatelessWidget {
  const _SupervisorProfileTab();

  Future<void> _confirmLogout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun supervisor?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(padding: _buttonPadding),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (shouldLogout != true) return;

    try {
      await AppDependencies.api.logout();
    } catch (_) {
      // Ignore failures; we'll still clear the local session.
    } finally {
      await AppDependencies.tokenStorage.clear();
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    }
  }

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
                backgroundImage: NetworkImage('https://picsum.photos/seed/supervisor/200'),
              ),
              const SizedBox(height: 14),
              Text(
                'Supervisor Dina',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(color: AppColors.midnightBlue, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Safety Oversight – Area Utara',
                style:
                    Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Ubah Kata Sandi'),
                subtitle: const Text('Perbarui keamanan akun secara berkala'),
                onTap: () {},
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Pengaturan'),
                subtitle: const Text('Preferensi notifikasi & bahasa'),
                onTap: () {},
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.dangerRed),
                title: const Text(
                  'Logout',
                  style: TextStyle(color: AppColors.dangerRed),
                ),
                onTap: () => _confirmLogout(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.slate),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style:
                Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.slate),
          ),
        ],
      ),
    );
  }
}

class _DailyStatusChip extends StatelessWidget {
  const _DailyStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = _dailyStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: color.withOpacity(0.16),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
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
        'Global ${status.label}',
        style: TextStyle(color: _color, fontWeight: FontWeight.w600, fontSize: 12),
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
        return AppColors.midnightBlue;
      case ActionStatus.completed:
        return AppColors.safeGreen;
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
