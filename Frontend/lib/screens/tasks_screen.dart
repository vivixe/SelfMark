import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      children: [
        Text('任务中心', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text(
          '查看批量处理进度与状态',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        _TaskPlaceholder(
          title: '示例任务',
          status: '等待中',
          progress: 0,
        ),
        const SizedBox(height: 12),
        _TaskPlaceholder(
          title: '周末出游',
          status: '进行中',
          progress: 0.42,
        ),
      ],
    );
  }
}

class _TaskPlaceholder extends StatelessWidget {
  const _TaskPlaceholder({
    required this.title,
    required this.status,
    required this.progress,
  });

  final String title;
  final String status;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.hourglass_empty_outlined, size: 20,
                  color: Colors.white.withValues(alpha: 0.7)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title, style: Theme.of(context).textTheme.titleLarge),
              ),
              Text(status, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress > 0 ? progress : null,
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
