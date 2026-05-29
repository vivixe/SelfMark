import 'package:flutter/material.dart';

import '../models/file_models.dart';
import '../services/api_client.dart';
import '../services/files_api_service.dart';
import '../theme/app_theme.dart';

class NasPickerScreen extends StatefulWidget {
  const NasPickerScreen({super.key, this.initialPath = 'input'});

  final String initialPath;

  @override
  State<NasPickerScreen> createState() => _NasPickerScreenState();
}

class _NasPickerScreenState extends State<NasPickerScreen> {
  final FilesApiService _api = filesApiService;
  final Set<String> _selectedPaths = {};

  BrowseResult? _browse;
  bool _loading = true;
  String? _error;
  String _currentPath = 'input';

  @override
  void initState() {
    super.initState();
    _currentPath = widget.initialPath;
    _loadDirectory();
  }

  Future<void> _loadDirectory({String? path}) async {
    setState(() {
      _loading = true;
      _error = null;
      if (path != null) {
        _currentPath = path;
      }
    });

    try {
      final result = await _api.browse(path: _currentPath);
      if (!mounted) return;
      setState(() {
        _browse = result;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  void _toggleSelection(String path) {
    setState(() {
      if (_selectedPaths.contains(path)) {
        _selectedPaths.remove(path);
      } else {
        _selectedPaths.add(path);
      }
    });
  }

  void _confirmSelection() {
    if (_selectedPaths.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请至少选择一张图片')),
      );
      return;
    }

    Navigator.pop(
      context,
      NasSelectionResult(
        folderPath: _browse?.currentPath ?? _currentPath,
        imagePaths: _selectedPaths.toList()..sort(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_browse?.currentPath.isEmpty == true ? 'NAS' : _currentPath),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BreadcrumbBar(
            breadcrumbs: _browse?.breadcrumbs ?? const [],
            onTap: (path) => _loadDirectory(path: path),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: _selectedPaths.isEmpty ? null : _confirmSelection,
            child: Text('确认选择 (${_selectedPaths.length})'),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _ErrorView(
        message: _error!,
        onRetry: () => _loadDirectory(),
      );
    }

    final browse = _browse!;
    if (browse.directories.isEmpty && browse.files.isEmpty) {
      return Center(
        child: Text(
          '此文件夹为空',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      children: [
        if (browse.directories.isNotEmpty) ...[
          Text('文件夹', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          ...browse.directories.map(
            (directory) => _DirectoryTile(
              directory: directory,
              onTap: () => _loadDirectory(path: directory.path),
            ),
          ),
          const SizedBox(height: 20),
        ],
        if (browse.files.isNotEmpty) ...[
          Text('图片', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1,
            ),
            itemCount: browse.files.length,
            itemBuilder: (context, index) {
              final file = browse.files[index];
              final selected = _selectedPaths.contains(file.path);
              return _ImageSelectTile(
                file: file,
                selected: selected,
                previewUrl: _api.previewUrl(file.previewUrl),
                onTap: () => _toggleSelection(file.path),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _BreadcrumbBar extends StatelessWidget {
  const _BreadcrumbBar({
    required this.breadcrumbs,
    required this.onTap,
  });

  final List<BreadcrumbItem> breadcrumbs;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    if (breadcrumbs.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: breadcrumbs.length,
        separatorBuilder: (context, index) => Icon(
          Icons.chevron_right,
          size: 16,
          color: Colors.white.withValues(alpha: 0.35),
        ),
        itemBuilder: (context, index) {
          final item = breadcrumbs[index];
          final isLast = index == breadcrumbs.length - 1;
          return Center(
            child: TextButton(
              onPressed: isLast ? null : () => onTap(item.path),
              child: Text(
                item.name,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: isLast
                          ? Colors.white
                          : AppColors.secondaryText,
                      fontSize: 13,
                    ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DirectoryTile extends StatelessWidget {
  const _DirectoryTile({
    required this.directory,
    required this.onTap,
  });

  final DirectoryItem directory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              children: [
                const Icon(Icons.folder_outlined, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    directory.name,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                Text(
                  '${directory.imageCount} 张',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Icon(
                  Icons.chevron_right,
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ImageSelectTile extends StatelessWidget {
  const _ImageSelectTile({
    required this.file,
    required this.selected,
    required this.previewUrl,
    required this.onTap,
  });

  final ImageItem file;
  final bool selected;
  final String previewUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ColoredBox(
              color: AppColors.surface,
              child: Image.network(
                previewUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.image_outlined,
                  color: Colors.white.withValues(alpha: 0.25),
                ),
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        value: progress.expectedTotalBytes != null
                            ? progress.cumulativeBytesLoaded /
                                progress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (selected)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white, width: 2),
                color: Colors.black.withValues(alpha: 0.35),
              ),
            ),
          Positioned(
            top: 6,
            right: 6,
            child: Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              color: selected ? Colors.white : Colors.white.withValues(alpha: 0.7),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text('重试'),
            ),
          ],
        ),
      ),
    );
  }
}
