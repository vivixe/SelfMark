import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class StyleScreen extends StatelessWidget {
  const StyleScreen({super.key});

  static const _templates = [
    '经典胶片框',
    '极简白边',
    '拍摄参数底栏',
    '全幅 EXIF 铭牌',
    '自定义',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      children: [
        Text('样式工坊', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text(
          '选择模板并微调边框与水印参数',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _templates.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final selected = index == 0;
              return Container(
                width: 140,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: selected ? AppColors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.6)
                        : AppColors.divider,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(
                      Icons.photo_outlined,
                      color: selected
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.45),
                    ),
                    const Spacer(),
                    Text(
                      _templates[index],
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: 13,
                            color: selected
                                ? Colors.white
                                : AppColors.secondaryText,
                          ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        _PlaceholderPanel(title: '字体与颜色'),
        const SizedBox(height: 12),
        _PlaceholderPanel(title: '边框与间距'),
      ],
    );
  }
}

class _PlaceholderPanel extends StatelessWidget {
  const _PlaceholderPanel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      padding: const EdgeInsets.all(20),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}
