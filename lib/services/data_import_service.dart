import 'dart:convert';
import 'dart:io';

import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../models/data_import_model.dart';

class DataImportService {
  final ApiClient _apiClient;

  DataImportService([ApiClient? apiClient])
      : _apiClient = apiClient ?? ApiClient();

  Future<DataSourceStatusModel?> getDataSourceStatus() async {
    try {
      final response = await _apiClient.get(
        ApiEndpoints.dataSourceStatus,
        requireAuth: true,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return DataSourceStatusModel.fromJson(data);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> uploadSalesFile(
    File file, {
    String dataType = 'sales',
  }) async {
    try {
      final streamed = await _apiClient.postMultipart(
        ApiEndpoints.dataImportUpload,
        fileField: 'file',
        file: file,
        fields: {'data_type': dataType},
        requireAuth: true,
      );
      final body = await streamed.stream.bytesToString();
      final data = jsonDecode(body) as Map<String, dynamic>;
      final ok =
          data['success'] == true ||
          streamed.statusCode == 200 ||
          streamed.statusCode == 201 ||
          streamed.statusCode == 202;

      return {
        'success': ok,
        'message':
            data['message']?.toString() ??
            (ok ? 'Upload accepted. Processing in backend.' : 'Upload failed.'),
        'job': data['job_id'] != null
            ? ImportJobModel.fromJson({...data, 'data_type': dataType})
            : null,
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
        'job': null,
      };
    }
  }

  Future<ImportJobModel?> getJobStatus(String jobId) async {
    try {
      final response = await _apiClient.get(
        ApiEndpoints.dataImportJobStatus(jobId),
        requireAuth: true,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return ImportJobModel.fromJson(data);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<List<EcommercePlatformModel>> getPlatforms() async {
    try {
      final response = await _apiClient.get(
        ApiEndpoints.integrationsPlatforms,
        requireAuth: true,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final list = data['platforms'] as List<dynamic>? ?? [];
        if (list.isNotEmpty) {
          return list
              .whereType<Map<String, dynamic>>()
              .map(EcommercePlatformModel.fromJson)
              .toList();
        }
      }
    } catch (_) {}
    return EcommercePlatformModel.defaultCatalog();
  }

  Future<Map<String, dynamic>> connectPlatform(
    String platformId,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.integrationConnect(platformId),
        body: payload,
        requireAuth: true,
      );
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final ok =
          data['success'] == true ||
          response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 202;

      return {
        'success': ok,
        'message':
            data['message']?.toString() ??
            (ok ? 'Store connected successfully.' : 'Connection failed.'),
        'auth_url': data['auth_url']?.toString(),
        'job': data['job_id'] != null ? ImportJobModel.fromJson(data) : null,
      };
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> triggerPlatformSync(String platformId) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.integrationSync(platformId),
        requireAuth: true,
      );
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final ok =
          data['success'] == true ||
          response.statusCode == 200 ||
          response.statusCode == 202;

      return {
        'success': ok,
        'message':
            data['message']?.toString() ??
            (ok ? 'Sync started in background.' : 'Failed to start sync.'),
        'job': data['job_id'] != null ? ImportJobModel.fromJson(data) : null,
      };
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<bool> disconnectPlatform(String platformId) async {
    try {
      final response = await _apiClient.delete(
        ApiEndpoints.integrationDisconnect(platformId),
        requireAuth: true,
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }
}
