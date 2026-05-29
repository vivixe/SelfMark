import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/file_models.dart';
import '../services/api_client.dart';
import '../services/files_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/home_action_button.dart';
import '../widgets/selection_dialogs.dart';
import 'nas_picker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FilesApiService _api = filesApiService;

  bool _uploading = false;
  DeviceUploadSelection? _deviceSelection;
  NasSelectionResult? _nasSelection;

  Future<void> _pickFromDevice() async {
    final pickResult = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
      withData: true,
    );
    if (!mounted || pickResult == null || pickResult.files.isEmpty) {
      return;
    }

    final folderInput = await showFolderNameDialog(context);
    if (!mounted || folderInput == null) {
      return;
    }

    final folderName = folderInput.isEmpty ? null : folderInput;
    final progress = ValueNotifier<double>(0);
    if (!mounted) return;

    setState(() => _uploading = true);
    unawaited(showUploadProgressDialog(context, progress: progress));

    try {
      final uploadResult = await _api.uploadPhotos(
        files: pickResult.files,
        folderName: folderName,
        onSendProgress: (sent, total) {
          if (total > 0) {
            progress.value = sent / total;
          }
        },
      );

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      setState(() {
        _uploading = false;
        _deviceSelection = DeviceUploadSelection(
          folderPath: uploadResult.folderPath,
          uploadResult: uploadResult,
        );
        _nasSelection = null;
      });

      final failedHint = uploadResult.failedCount > 0
          ? '，${uploadResult.failedCount} 张失败'
          : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '已上传 ${uploadResult.uploadedCount} 张至 ${uploadResult.folderPath}$failedHint',
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      setState(() => _uploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      setState(() => _uploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('上传失败，请稍后重试')),
      );
    }
  }

  Future<void> _openNasPicker() async {
    final result = await Navigator.push<NasSelectionResult>(
      context,
      MaterialPageRoute(builder: (_) => const NasPickerScreen()),
    );
    if (!mounted || result == null) return;
    setState(() {
      _nasSelection = result;
      _deviceSelection = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已选择 ${result.imagePaths.length} 张 NAS 图片')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      children: [
        Text('SelfMark', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text(
          '我的照片，我印参数。',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Text(
          '服务地址：${AppConfig.apiBaseUrl}',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: HomeActionButton(
                icon: Icons.upload_outlined,
                label: '从当前设备上传',
                loading: _uploading,
                onTap: _uploading ? null : _pickFromDevice,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: HomeActionButton(
                icon: Icons.folder_outlined,
                label: '从 NAS 中选取',
                onTap: _openNasPicker,
              ),
            ),
          ],
        ),
        if (_deviceSelection != null) ...[
          const SizedBox(height: 20),
          SelectionSummaryCard(
            title: '本地上传完成',
            subtitle: _deviceSelection!.folderPath,
            count: _deviceSelection!.uploadResult.uploadedCount,
            onClear: () => setState(() => _deviceSelection = null),
          ),
        ],
        if (_nasSelection != null) ...[
          const SizedBox(height: 20),
          SelectionSummaryCard(
            title: 'NAS 已选图片',
            subtitle: _nasSelection!.folderPath.isEmpty
                ? 'photos'
                : _nasSelection!.folderPath,
            count: _nasSelection!.imagePaths.length,
            onClear: () => setState(() => _nasSelection = null),
          ),
        ],
        const SizedBox(height: 32),
        Text('历史任务', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Container(
          height: 120,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Text(
            '暂无历史任务',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
