import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../application/inspector_task.dart';
import '../pages/inspector_task_detail_page.dart';

class InspectorTaskCard extends StatelessWidget {
  const InspectorTaskCard({super.key, required this.task});

  final InspectorTask task;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => InspectorTaskDetailPage(task: task),
            ),
          );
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
                          task.isInspected ? 'Sudah diperiksa' : 'Belum diperiksa',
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
}
