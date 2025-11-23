import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../application/inspector_report.dart';
import 'inspector_report_detail_page.dart';

class InspectorReportHistoryPage extends StatefulWidget {
  const InspectorReportHistoryPage({super.key});

  @override
  State<InspectorReportHistoryPage> createState() => _InspectorReportHistoryPageState();
}

class _InspectorReportHistoryPageState extends State<InspectorReportHistoryPage> {
  DateTimeRange? _selectedRange;
  late Future<List<InspectorReport>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _reportsFuture = _loadReports();
  }

  Future<List<InspectorReport>> _loadReports() async {
    final filters = <String, dynamic>{'per_page': 100};
    final range = _selectedRange;
    if (range != null) {
      filters['from_date'] = _dateParam(range.start);
      filters['to_date'] = _dateParam(range.end);
    }

    final response = await AppDependencies.api.listInspectionReports(filters: filters);
    final reports = response.data.map(InspectorReport.fromModel).toList()
      ..sort((a, b) => b.reportedAt.compareTo(a.reportedAt));
    return reports;
  }

  Future<void> _refreshReports() async {
    final future = _loadReports();
    setState(() {
      _reportsFuture = future;
    });
    await future;
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final initial = _selectedRange ??
        DateTimeRange(start: now.subtract(const Duration(days: 7)), end: now);
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
      initialDateRange: initial,
      helpText: 'Filter laporan berdasarkan tanggal',
      saveText: 'Terapkan',
    );
    if (range != null && mounted) {
      setState(() => _selectedRange = range);
      await _refreshReports();
    }
  }

  void _clearFilter() {
    setState(() => _selectedRange = null);
    _refreshReports();
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
  }

  String _dateParam(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return '${normalized.year.toString().padLeft(4, '0')}-'
        '${normalized.month.toString().padLeft(2, '0')}-'
        '${normalized.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Laporan'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: FutureBuilder<List<InspectorReport>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          final body = Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.filter_alt_outlined, color: AppColors.primaryBlue),
                          const SizedBox(width: 8),
                          Text(
                            'Filter Tanggal',
                            style: Theme.of(context).textTheme.titleMedium,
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
                              _selectedRange == null
                                  ? 'Semua tanggal'
                                  : '${_formatDate(_selectedRange!.start)} -\n${_formatDate(_selectedRange!.end)}',
                              style: const TextStyle(color: AppColors.midnightBlue),
                            ),
                            selected: _selectedRange != null,
                            onSelected: (_) => _pickDateRange(),
                          ),
                          OutlinedButton.icon(
                            onPressed: _pickDateRange,
                            icon: const Icon(Icons.calendar_today_rounded),
                            label: const Text('Pilih rentang tanggal'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: _buildReportBody(context, snapshot),
                ),
              ),
            ],
          );

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Stack(
              children: [
                body,
                const Center(child: CircularProgressIndicator()),
              ],
            );
          }

          return body;
        },
      ),
    );
  }

  Widget _buildReportBody(
    BuildContext context,
    AsyncSnapshot<List<InspectorReport>> snapshot,
  ) {
    if (snapshot.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat laporan inspeksi',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                snapshot.error.toString(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _refreshReports,
                child: const Text('Muat ulang'),
              ),
            ],
          ),
        ),
      );
    }

    final reports = snapshot.data ?? const [];

    if (reports.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshReports,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            SizedBox(height: 120),
            Icon(Icons.inbox_rounded, size: 64, color: AppColors.slate),
            SizedBox(height: 12),
            Text(
              'Tidak ada laporan pada rentang tanggal ini',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshReports,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        itemBuilder: (context, index) {
          final report = reports[index];
          return _ReportCard(
            report: report,
            formattedDate: _formatDate(report.reportedAt),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => InspectorReportDetailPage(report: report),
                ),
              );
            },
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemCount: reports.length,
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.report,
    required this.formattedDate,
    required this.onTap,
  });

  final InspectorReport report;
  final String formattedDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.background),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Color(report.statusColor).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.shield_rounded,
                    color: Color(report.statusColor),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        report.location,
                        style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.slate),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(report.statusLabel),
                  backgroundColor: Color(report.statusColor).withOpacity(0.12),
                  labelStyle: TextStyle(color: Color(report.statusColor)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              report.description,
              style: Theme.of(context).textTheme.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 16, color: AppColors.slate),
                const SizedBox(width: 6),
                Text(
                  formattedDate,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                const Icon(Icons.chevron_right),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
