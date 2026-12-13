import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/string_resources.dart';
import '../../update_constants.dart';
import '../models/update_info_model.dart';

class UpdateRemoteDataSource {
  final Dio _dio;
  final StringResources _strings;

  const UpdateRemoteDataSource(this._dio, this._strings);

  Future<UpdateInfoModel> getLatestRelease() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        UpdateConstants.releaseApiUrl,
        options: Options(
          headers: {'Accept': 'application/vnd.github+json'},
        ),
      );
      final data = response.data;
      if (data == null) {
        throw AppException(_strings.get('update_check_failed'));
      }
      return UpdateInfoModel.fromJson(data);
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      throw ApiException(
        code == null
            ? _strings.get('update_check_failed')
            : _strings.format('update_check_failed_with_code', {'code': code}),
        statusCode: code,
      );
    }
  }

  Future<void> downloadApk(
    String url,
    String savePath, {
    required void Function(double progress) onProgress,
  }) async {
    try {
      await _dio.download(
        url,
        savePath,
        options: Options(
          followRedirects: true,
          receiveTimeout: const Duration(minutes: 5),
        ),
        onReceiveProgress: (received, total) {
          if (total > 0) onProgress(received / total);
        },
      );
    } on DioException catch (error) {
      throw AppException(_strings.format('update_download_failed_message', {
        'error': error.message ?? _strings.get('update_unknown_error'),
      }));
    }
  }
}
