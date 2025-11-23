import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../application/inspector_report.dart';

class InspectorReportDetailPage extends StatelessWidget {
  const InspectorReportDetailPage({super.key, required this.report});

  final InspectorReport report;

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
  }

  String _formatDateOnly(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  bool _hasVerification(InspectorReport report) {
    return report.verificationDecision != null ||
        report.supervisorDecision != null ||
        (report.supervisorNotes != null && report.supervisorNotes!.isNotEmpty) ||
        report.autoVerifiedAt != null;
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = '${_formatDate(report.reportedAt)} WIB';
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Laporan'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _DetailSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.midnightBlue,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  report.location,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: AppColors.slate),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StatusChip(
                      label: report.statusLabel,
                      background: Color(report.statusColor).withOpacity(0.15),
                      foreground: Color(report.statusColor),
                    ),
                    const SizedBox(width: 12),
                    Row(
                      children: [
                        const Icon(Icons.schedule_rounded,
                            size: 18, color: AppColors.slate),
                        const SizedBox(width: 6),
                        Text(
                          formattedDate,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.slate),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _InfoRow(label: 'ID Laporan', value: report.id),
                const SizedBox(height: 10),
                _InfoRow(label: 'Shift', value: report.shift),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (_hasVerification(report))
            _DetailSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle(title: 'Verification & Review'),
                  const SizedBox(height: 12),
                  if (report.verificationLabel != null)
                    _StatusChip(
                      label: () {
                        final source = report.verificationSource?.trim();
                        return (source == null || source.isEmpty)
                            ? report.verificationLabel!
                            : '${report.verificationLabel!} • $source';
                      }(),
                      background: Color(report.verificationColor ?? 0xFF95A5A6).withOpacity(0.12),
                      foreground: Color(report.verificationColor ?? 0xFF95A5A6),
                    ),
                  if (report.autoVerifiedAt != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Auto verified at ${_formatDate(report.autoVerifiedAt!)} WIB',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.slate),
                    ),
                  ],
                  if (report.supervisorDecisionLabel != null ||
                      report.supervisorNotes != null) ...[
                    const SizedBox(height: 16),
                    _ReviewCard(
                      report: report,
                      formatDate: _formatDate,
                      formatDateOnly: _formatDateOnly,
                    ),
                  ],
                ],
              ),
            ),
          if (_hasVerification(report)) const SizedBox(height: 20),
          _DetailSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(title: 'Dokumentasi Area'),
                const SizedBox(height: 12),
                if (report.photoUrls.isEmpty)
                  Text(
                    'Tidak ada foto yang dilampirkan.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.slate),
                  )
                else
                  SizedBox(
                    height: 112,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) {
                        final url = report.photoUrls[index];
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: Image.network(
                              url,
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemCount: report.photoUrls.length,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _DetailSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(title: 'Status & Kategori Bahaya'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _StatusChip(
                      label: report.statusLabel,
                      background: Color(report.statusColor).withOpacity(0.15),
                      foreground: Color(report.statusColor),
                    ),
                    _StatusChip(
                      label: report.hazardLabel,
                      background: AppColors.primaryBlue.withOpacity(0.1),
                      foreground: AppColors.primaryBlue,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _DetailSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(title: 'Deskripsi Temuan'),
                const SizedBox(height: 12),
                Text(
                  report.description,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.midnightBlue),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _DetailSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(title: 'Lokasi & Waktu'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFD),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE3E8EF)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.my_location, color: AppColors.primaryBlue),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              report.locationDetail,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formattedDate,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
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
          width: 120,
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
                .bodyLarge
                ?.copyWith(color: AppColors.midnightBlue, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.report,
    required this.formatDate,
    required this.formatDateOnly,
  });

  final InspectorReport report;
  final String Function(DateTime) formatDate;
  final String Function(DateTime) formatDateOnly;

  @override
  Widget build(BuildContext context) {
    final reviewer = report.supervisorName ?? 'Supervisor';
    final reviewedAt = report.supervisorReviewedAt;
    final notes = report.supervisorNotes;
    final decisionLabel = report.supervisorDecisionLabel ?? report.verificationLabel;
    final color = report.supervisorDecisionColor ?? report.verificationColor ?? 0xFF95A5A6;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F8FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Color(color).withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Color(color).withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.verified_user, color: Color(color)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      decisionLabel ?? 'Reviewed',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: Color(color)),
                    ),
                    Text(
                      'By $reviewer${reviewedAt != null ? ' • ${formatDateOnly(reviewedAt)}' : ''}',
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
          if (notes != null && notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              notes,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.midnightBlue),
            ),
          ],
          if (reviewedAt != null) ...[
            const SizedBox(height: 8),
            Text(
              'Reviewed at ${formatDate(reviewedAt)} WIB',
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
}
