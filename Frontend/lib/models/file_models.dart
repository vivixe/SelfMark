class BreadcrumbItem {
  const BreadcrumbItem({required this.name, required this.path});

  final String name;
  final String path;

  factory BreadcrumbItem.fromJson(Map<String, dynamic> json) {
    return BreadcrumbItem(
      name: json['name'] as String,
      path: json['path'] as String? ?? '',
    );
  }
}

class DirectoryItem {
  const DirectoryItem({
    required this.name,
    required this.path,
    required this.imageCount,
    this.modifiedAt,
  });

  final String name;
  final String path;
  final int imageCount;
  final String? modifiedAt;

  factory DirectoryItem.fromJson(Map<String, dynamic> json) {
    return DirectoryItem(
      name: json['name'] as String,
      path: json['path'] as String,
      imageCount: json['image_count'] as int? ?? 0,
      modifiedAt: json['modified_at'] as String?,
    );
  }
}

class ImageItem {
  const ImageItem({
    required this.name,
    required this.path,
    required this.size,
    required this.extension,
    required this.previewUrl,
    this.modifiedAt,
  });

  final String name;
  final String path;
  final int size;
  final String extension;
  final String previewUrl;
  final String? modifiedAt;

  factory ImageItem.fromJson(Map<String, dynamic> json) {
    return ImageItem(
      name: json['name'] as String,
      path: json['path'] as String,
      size: json['size'] as int? ?? 0,
      extension: json['extension'] as String? ?? '',
      previewUrl: json['preview_url'] as String? ?? '',
      modifiedAt: json['modified_at'] as String?,
    );
  }
}

class BrowseResult {
  const BrowseResult({
    required this.currentPath,
    required this.parentPath,
    required this.breadcrumbs,
    required this.totalDirectories,
    required this.totalFiles,
    required this.page,
    required this.pageSize,
    required this.directories,
    required this.files,
  });

  final String currentPath;
  final String? parentPath;
  final List<BreadcrumbItem> breadcrumbs;
  final int totalDirectories;
  final int totalFiles;
  final int page;
  final int pageSize;
  final List<DirectoryItem> directories;
  final List<ImageItem> files;

  factory BrowseResult.fromJson(Map<String, dynamic> json) {
    return BrowseResult(
      currentPath: json['current_path'] as String? ?? '',
      parentPath: json['parent_path'] as String?,
      breadcrumbs: (json['breadcrumbs'] as List<dynamic>? ?? [])
          .map((item) => BreadcrumbItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalDirectories: json['total_directories'] as int? ?? 0,
      totalFiles: json['total_files'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      pageSize: json['page_size'] as int? ?? 50,
      directories: (json['directories'] as List<dynamic>? ?? [])
          .map((item) => DirectoryItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      files: (json['files'] as List<dynamic>? ?? [])
          .map((item) => ImageItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class UploadedFileInfo {
  const UploadedFileInfo({
    required this.name,
    required this.path,
    required this.size,
  });

  final String name;
  final String path;
  final int size;

  factory UploadedFileInfo.fromJson(Map<String, dynamic> json) {
    return UploadedFileInfo(
      name: json['name'] as String,
      path: json['path'] as String,
      size: json['size'] as int? ?? 0,
    );
  }
}

class UploadResult {
  const UploadResult({
    required this.folderName,
    required this.folderPath,
    required this.uploadedCount,
    required this.failedCount,
    required this.files,
  });

  final String folderName;
  final String folderPath;
  final int uploadedCount;
  final int failedCount;
  final List<UploadedFileInfo> files;

  factory UploadResult.fromJson(Map<String, dynamic> json) {
    return UploadResult(
      folderName: json['folder_name'] as String,
      folderPath: json['folder_path'] as String,
      uploadedCount: json['uploaded_count'] as int? ?? 0,
      failedCount: json['failed_count'] as int? ?? 0,
      files: (json['files'] as List<dynamic>? ?? [])
          .map((item) => UploadedFileInfo.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class NasSelectionResult {
  const NasSelectionResult({
    required this.folderPath,
    required this.imagePaths,
  });

  final String folderPath;
  final List<String> imagePaths;
}

class DeviceUploadSelection {
  const DeviceUploadSelection({
    required this.folderPath,
    required this.uploadResult,
  });

  final String folderPath;
  final UploadResult uploadResult;
}
