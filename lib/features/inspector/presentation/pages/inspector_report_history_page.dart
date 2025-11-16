import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../application/inspector_report.dart';
import 'inspector_report_detail_page.dart';

class InspectorReportHistoryPage extends StatefulWidget {
  const InspectorReportHistoryPage({super.key});

  @override
  State<InspectorReportHistoryPage> createState() => _InspectorReportHistoryPageState();
}

class _InspectorReportHistoryPageState extends State<InspectorReportHistoryPage> {
  DateTimeRange? _selectedRange;

  List<InspectorReport> get _filteredReports {
    final list = demoInspectorReports.where((report) {
      final range = _selectedRange;
      if (range == null) return true;
      final start = DateTime(range.start.year, range.start.month, range.start.day);
      final end = DateTime(
        range.end.year,
        range.end.month,
        range.end.day,
        23,
        59,
        59,
      );
      return !(report.reportedAt.isBefore(start) || report.reportedAt.isAfter(end));
    }).toList()
      ..sort((a, b) => b.reportedAt.compareTo(a.reportedAt));
    return list;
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
    }
  }

  void _clearFilter() {
    setState(() => _selectedRange = null);
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final reports = _filteredReports;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Laporan'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: Column(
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
              child: reports.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.inbox_rounded, size: 64, color: AppColors.slate),
                            SizedBox(height: 12),
                            Text(
                              'Tidak ada laporan pada rentang tanggal ini',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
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
            ),
          ),
        ],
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
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.slate.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    report.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Color(report.statusColor).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    report.statusLabel,
                    style: TextStyle(
                      color: Color(report.statusColor),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              report.location,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.midnightBlue),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 16, color: AppColors.slate),
                const SizedBox(width: 6),
                Text(
                  formattedDate,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.slate),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'ID Laporan: ${report.id}',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.slate),
            ),
          ],
        ),
      ),
    );
  }
}
