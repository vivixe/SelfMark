import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

import '../models/file_models.dart';
import 'api_client.dart';

class FilesApiService {
  FilesApiService({ApiClient? client}) : _client = client ?? apiClient;

  final ApiClient _client;

  Future<BrowseResult> browse({
    String path = '',
    int page = 1,
    int pageSize = 50,
  }) {
    return _client.getJson(
      '/api/files/browse',
      queryParameters: {
        'path': path,
        'page': page,
        'page_size': pageSize,
      },
      parser: BrowseResult.fromJson,
    );
  }

  String previewUrl(String previewPath) {
    return _client.resolveUrl(previewPath);
  }

  Future<UploadResult> uploadPhotos({
    required List<PlatformFile> files,
    String? folderName,
    String targetPath = 'input',
    ProgressCallback? onSendProgress,
  }) async {
    final formData = FormData();
    formData.fields.add(MapEntry('target_path', targetPath));
    if (folderName != null && folderName.trim().isNotEmpty) {
      formData.fields.add(MapEntry('folder_name', folderName.trim()));
    }

    for (final file in files) {
      formData.files.add(
        MapEntry(
          'files',
          await _toMultipartFile(file),
        ),
      );
    }

    return _client.postMultipart(
      path: '/api/files/upload',
      formData: formData,
      onSendProgress: onSendProgress,
      parser: UploadResult.fromJson,
    );
  }

  Future<MultipartFile> _toMultipartFile(PlatformFile file) async {
    if (file.path != null) {
      return MultipartFile.fromFile(
        file.path!,
        filename: file.name,
      );
    }
    if (file.bytes != null) {
      return MultipartFile.fromBytes(
        file.bytes!,
        filename: file.name,
      );
    }
    throw ApiException('无法读取文件：${file.name}');
  }
}

final filesApiService = FilesApiService();
