class ImportJobModel {
  final String jobId;
  final String status; // queued | processing | completed | failed
  final int progressPct;
  final int processedRows;
  final int totalRows;
  final String? errorMessage;
  final String? dataType;

  const ImportJobModel({
    required this.jobId,
    required this.status,
    this.progressPct = 0,
    this.processedRows = 0,
    this.totalRows = 0,
    this.errorMessage,
    this.dataType,
  });

  bool get isQueued => status == 'queued';
  bool get isProcessing => status == 'processing';
  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';
  bool get isRunning => isQueued || isProcessing;

  factory ImportJobModel.fromJson(Map<String, dynamic> json) {
    return ImportJobModel(
      jobId: json['job_id']?.toString() ?? '',
      status: (json['status']?.toString() ?? 'queued').toLowerCase(),
      progressPct: (json['progress_pct'] as num?)?.toInt() ?? 0,
      processedRows: (json['processed_rows'] as num?)?.toInt() ?? 0,
      totalRows: (json['total_rows'] as num?)?.toInt() ?? 0,
      errorMessage: json['error_message']?.toString(),
      dataType: json['data_type']?.toString(),
    );
  }
}

class EcommercePlatformModel {
  final String id;
  final String name;
  final String description;
  final String authType; // oauth | api_key
  final String status; // connected | syncing | disconnected
  final String? storeName;
  final String? lastSyncedAt;

  const EcommercePlatformModel({
    required this.id,
    required this.name,
    this.description = '',
    this.authType = 'oauth',
    this.status = 'disconnected',
    this.storeName,
    this.lastSyncedAt,
  });

  bool get isConnected => status == 'connected' || status == 'syncing';
  bool get isSyncing => status == 'syncing';

  factory EcommercePlatformModel.fromJson(Map<String, dynamic> json) {
    return EcommercePlatformModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      authType: (json['auth_type']?.toString() ?? 'oauth').toLowerCase(),
      status: (json['status']?.toString() ?? 'disconnected').toLowerCase(),
      storeName: json['store_name']?.toString(),
      lastSyncedAt: json['last_synced_at']?.toString(),
    );
  }

  EcommercePlatformModel copyWith({
    String? status,
    String? storeName,
    String? lastSyncedAt,
  }) {
    return EcommercePlatformModel(
      id: id,
      name: name,
      description: description,
      authType: authType,
      status: status ?? this.status,
      storeName: storeName ?? this.storeName,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  static List<EcommercePlatformModel> defaultCatalog() {
    return const [
      EcommercePlatformModel(
        id: 'shopify',
        name: 'Shopify',
        description: 'Sync orders, SKUs & inventory in real time',
        authType: 'oauth',
      ),
      EcommercePlatformModel(
        id: 'woocommerce',
        name: 'WooCommerce',
        description: 'Connect your WordPress WooCommerce store',
        authType: 'api_key',
      ),
      EcommercePlatformModel(
        id: 'amazon',
        name: 'Amazon Seller',
        description: 'Track Amazon marketplace sales & returns',
        authType: 'oauth',
      ),
      EcommercePlatformModel(
        id: 'flipkart',
        name: 'Flipkart',
        description: 'Import Flipkart seller orders & stock',
        authType: 'api_key',
      ),
      EcommercePlatformModel(
        id: 'myntra',
        name: 'Myntra',
        description: 'Sync Myntra fashion sales & returns',
        authType: 'api_key',
      ),
    ];
  }
}

class DataSourceStatusModel {
  final bool hasImportedData;
  final List<EcommercePlatformModel> connectedPlatforms;
  final ImportJobModel? activeJob;

  const DataSourceStatusModel({
    required this.hasImportedData,
    this.connectedPlatforms = const [],
    this.activeJob,
  });

  bool get hasAnyDataSource => hasImportedData || connectedPlatforms.isNotEmpty;

  factory DataSourceStatusModel.fromJson(Map<String, dynamic> json) {
    final platformsJson = json['connected_platforms'] as List<dynamic>? ?? [];
    final platforms = platformsJson
        .whereType<Map<String, dynamic>>()
        .map(EcommercePlatformModel.fromJson)
        .toList();

    final activeJobJson = json['active_job'];
    return DataSourceStatusModel(
      hasImportedData: json['has_imported_data'] == true,
      connectedPlatforms: platforms,
      activeJob: activeJobJson is Map<String, dynamic>
          ? ImportJobModel.fromJson(activeJobJson)
          : null,
    );
  }
}
