import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../application/inspector_task.dart';
import '../pages/inspector_task_detail_page.dart';

class InspectorTaskCard extends StatelessWidget {
  const InspectorTaskCard({
    super.key,
    required this.task,
    this.onReportSubmitted,
  });

  final InspectorTask task;
  final Future<void> Function()? onReportSubmitted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () async {
          final result = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => InspectorTaskDetailPage(task: task),
            ),
          );
          if (result == true) {
            if (onReportSubmitted != null) {
              await onReportSubmitted!();
            }
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Laporan inspeksi tersimpan.')),
              );
            }
          }
        },
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE8EDF2)),
          ),
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F6FA),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  task.isInspected ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: task.isInspected ? AppColors.safeGreen : AppColors.slate,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (task.hasNotification)
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.safetyAmber.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.notifications_active_outlined,
                              color: AppColors.safetyAmber,
                              size: 16,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${task.location} • ${task.shift}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.slate),
                    ),
                    if (task.latestReportDate != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _latestReportLabel(),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.slate),
                      ),
                    ],
                    if (task.latestVerificationLabel != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: task.latestVerificationColor == null
                                ? AppColors.slate
                                : Color(task.latestVerificationColor!),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Verification: ${task.latestVerificationLabel}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: task.latestVerificationColor == null
                                        ? AppColors.midnightBlue
                                        : Color(task.latestVerificationColor!),
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Color(task.statusColor).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            task.statusLabel,
                            style: TextStyle(
                              color: Color(task.statusColor),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          task.isInspected ? 'Reported' : 'Not Reported',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color:
                                    task.isInspected ? AppColors.safeGreen : AppColors.slate,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _latestReportLabel() {
    final date = task.latestReportDate;
    if (date == null) return '';
    final status = task.latestReportStatus ?? '-';
    return 'Last report ${_formatDate(date)} • Status $status';
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }
}
