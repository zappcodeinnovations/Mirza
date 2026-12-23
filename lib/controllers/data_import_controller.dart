import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/data_import_model.dart';
import '../services/data_import_service.dart';

class DataImportController extends ChangeNotifier {
  static const String _skipPopupKey = 'skip_home_import_popup';

  final DataImportService _service;

  DataImportController([DataImportService? service])
      : _service = service ?? DataImportService();

  DataSourceStatusModel? _dataSourceStatus;
  List<EcommercePlatformModel> _platforms =
      EcommercePlatformModel.defaultCatalog();
  ImportJobModel? _activeJob;

  bool _isLoadingPlatforms = false;
  bool _isUploading = false;
  bool _isConnecting = false;
  bool _hasCheckedPopupThisSession = false;
  String? _errorMessage;
  String? _statusMessage;

  Timer? _pollTimer;
  VoidCallback? _onJobCompletedCallback;

  DataSourceStatusModel? get dataSourceStatus => _dataSourceStatus;
  List<EcommercePlatformModel> get platforms => _platforms;
  ImportJobModel? get activeJob => _activeJob;
  bool get isLoadingPlatforms => _isLoadingPlatforms;
  bool get isUploading => _isUploading;
  bool get isConnecting => _isConnecting;
  bool get hasCheckedPopupThisSession => _hasCheckedPopupThisSession;
  String? get errorMessage => _errorMessage;
  String? get statusMessage => _statusMessage;

  bool get hasAnyDataSource => _dataSourceStatus?.hasAnyDataSource ?? false;

  void setOnJobCompleted(VoidCallback? callback) {
    _onJobCompletedCallback = callback;
  }

  /// Returns true only when the user has NOT provided their own data yet
  /// and has not dismissed the Home page import popup.
  Future<bool> checkShouldShowImportPopup({
    bool hasExistingDashboardData = false,
  }) async {
    if (_hasCheckedPopupThisSession) return false;
    _hasCheckedPopupThisSession = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final skipped = prefs.getBool(_skipPopupKey) ?? false;
      if (skipped) return false;

      final status = await _service.getDataSourceStatus();
      if (status != null) {
        _dataSourceStatus = status;
        if (status.activeJob != null) {
          _activeJob = status.activeJob;
          if (_activeJob!.isRunning) {
            _startPolling(_activeJob!.jobId);
          }
        }
        notifyListeners();
        return !status.hasAnyDataSource;
      }
    } catch (_) {
      // Fall through to dashboard data check.
    }

    return !hasExistingDashboardData;
  }

  Future<void> skipImportPopup() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_skipPopupKey, true);
  }

  Future<void> loadPlatforms() async {
    _isLoadingPlatforms = true;
    notifyListeners();
    try {
      _platforms = await _service.getPlatforms();
    } finally {
      _isLoadingPlatforms = false;
      notifyListeners();
    }
  }

  Future<bool> uploadSalesFile(
    File file, {
    String dataType = 'sales',
    VoidCallback? onCompleted,
  }) async {
    if (onCompleted != null) {
      _onJobCompletedCallback = onCompleted;
    }

    _isUploading = true;
    _errorMessage = null;
    _statusMessage = null;
    notifyListeners();

    try {
      final result = await _service.uploadSalesFile(file, dataType: dataType);
      final success = result['success'] == true;
      _statusMessage = result['message']?.toString();

      if (success) {
        final job = result['job'] as ImportJobModel?;
        if (job != null && job.jobId.isNotEmpty) {
          _activeJob = job;
          if (job.isRunning) {
            _startPolling(job.jobId);
          } else if (job.isCompleted) {
            _onJobCompletedCallback?.call();
          }
        } else {
          // Backend accepted upload without a job_id; create a local tracking state.
          _activeJob = ImportJobModel(
            jobId: '',
            status: 'completed',
            progressPct: 100,
            dataType: dataType,
          );
          _onJobCompletedCallback?.call();
        }
        _dataSourceStatus = DataSourceStatusModel(
          hasImportedData: true,
          connectedPlatforms: _dataSourceStatus?.connectedPlatforms ?? [],
          activeJob: _activeJob,
        );
        return true;
      } else {
        _errorMessage = _statusMessage ?? 'Failed to upload data file.';
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> connectPlatform(
    String platformId,
    Map<String, dynamic> payload, {
    VoidCallback? onCompleted,
  }) async {
    if (onCompleted != null) {
      _onJobCompletedCallback = onCompleted;
    }

    _isConnecting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.connectPlatform(platformId, payload);
      if (result['success'] == true) {
        final storeName =
            payload['store_domain']?.toString() ??
            payload['store_name']?.toString();
        _platforms = _platforms
            .map(
              (p) => p.id == platformId
                  ? p.copyWith(status: 'connected', storeName: storeName)
                  : p,
            )
            .toList();

        final job = result['job'] as ImportJobModel?;
        if (job != null && job.jobId.isNotEmpty) {
          _activeJob = job;
          if (job.isRunning) {
            _startPolling(job.jobId);
          }
        }
      } else {
        _errorMessage = result['message']?.toString();
      }
      return result;
    } finally {
      _isConnecting = false;
      notifyListeners();
    }
  }

  Future<bool> triggerPlatformSync(
    String platformId, {
    VoidCallback? onCompleted,
  }) async {
    if (onCompleted != null) {
      _onJobCompletedCallback = onCompleted;
    }

    _isConnecting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.triggerPlatformSync(platformId);
      if (result['success'] == true) {
        _platforms = _platforms
            .map((p) => p.id == platformId ? p.copyWith(status: 'syncing') : p)
            .toList();
        final job = result['job'] as ImportJobModel?;
        if (job != null && job.jobId.isNotEmpty) {
          _activeJob = job;
          if (job.isRunning) {
            _startPolling(job.jobId);
          }
        }
        return true;
      }
      _errorMessage = result['message']?.toString();
      return false;
    } finally {
      _isConnecting = false;
      notifyListeners();
    }
  }

  Future<bool> disconnectPlatform(String platformId) async {
    _isConnecting = true;
    notifyListeners();
    try {
      final ok = await _service.disconnectPlatform(platformId);
      if (ok) {
        _platforms = _platforms
            .map(
              (p) => p.id == platformId
                  ? p.copyWith(status: 'disconnected', storeName: null)
                  : p,
            )
            .toList();
      }
      return ok;
    } finally {
      _isConnecting = false;
      notifyListeners();
    }
  }

  void _startPolling(String jobId) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => pollJobStatus(jobId),
    );
  }

  @visibleForTesting
  Future<void> pollJobStatus(String jobId) async {
    final updated = await _service.getJobStatus(jobId);
    if (updated == null) return;

    _activeJob = updated;
    if (updated.isCompleted) {
      _pollTimer?.cancel();
      _pollTimer = null;
      _onJobCompletedCallback?.call();
    } else if (updated.isFailed) {
      _pollTimer?.cancel();
      _pollTimer = null;
      _errorMessage = updated.errorMessage ?? 'Data import failed.';
    }
    notifyListeners();
  }

  void dismissBanner() {
    if (_activeJob != null && !_activeJob!.isRunning) {
      _activeJob = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
