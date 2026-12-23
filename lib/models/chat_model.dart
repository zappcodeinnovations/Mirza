class ChatKpiItem {
  final String label;
  final String value;

  const ChatKpiItem({required this.label, required this.value});

  factory ChatKpiItem.fromJson(Map<String, dynamic> json) {
    return ChatKpiItem(
      label: json['label']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
    );
  }
}

class ChatChartData {
  final String title;
  final String type; // 'bar' | 'line'
  final List<String> labels;
  final List<double> values;

  const ChatChartData({
    required this.title,
    this.type = 'bar',
    this.labels = const [],
    this.values = const [],
  });

  bool get isValid => labels.isNotEmpty && values.isNotEmpty;

  factory ChatChartData.fromJson(Map<String, dynamic> json) {
    final labels = (json['labels'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    final values = (json['values'] as List<dynamic>? ?? [])
        .map((e) => (e as num?)?.toDouble() ?? 0.0)
        .toList();
    return ChatChartData(
      title: json['title']?.toString() ?? '',
      type: (json['type']?.toString() ?? 'bar').toLowerCase(),
      labels: labels,
      values: values,
    );
  }
}

class ChatTableData {
  final List<String> headers;
  final List<List<String>> rows;

  const ChatTableData({
    this.headers = const [],
    this.rows = const [],
  });

  bool get isValid => headers.isNotEmpty && rows.isNotEmpty;

  factory ChatTableData.fromJson(Map<String, dynamic> json) {
    final headers = (json['headers'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    final rows = (json['rows'] as List<dynamic>? ?? [])
        .whereType<List<dynamic>>()
        .map((row) => row.map((cell) => cell.toString()).toList())
        .toList();
    return ChatTableData(headers: headers, rows: rows);
  }
}

class StockCardData {
  final String sku;
  final String name;
  final int totalStock;
  final int onlineStock;
  final int warehouseStock;
  final int otherStock;
  final String comment;

  StockCardData({
    required this.sku,
    required this.name,
    required this.totalStock,
    required this.onlineStock,
    required this.warehouseStock,
    required this.otherStock,
    required this.comment,
  });

  factory StockCardData.fromJson(Map<String, dynamic> json) {
    return StockCardData(
      sku: json['sku_code']?.toString() ?? json['sku']?.toString() ?? '',
      name: json['sku_name']?.toString() ?? json['name']?.toString() ?? '',
      totalStock: (json['total_stock'] as num?)?.toInt() ?? 0,
      onlineStock: (json['online_stock'] as num?)?.toInt() ?? 0,
      warehouseStock: (json['warehouse_stock'] as num?)?.toInt() ?? 0,
      otherStock: (json['other_stock'] as num?)?.toInt() ?? 0,
      comment: json['comment']?.toString() ?? '',
    );
  }

  /// Extract structured stock layout from legacy CARD_START ... CARD_END text
  static StockCardData? parse(String text) {
    if (!text.contains('CARD_START') || !text.contains('CARD_END')) {
      return null;
    }

    try {
      final startIndex = text.indexOf('CARD_START') + 'CARD_START'.length;
      final endIndex = text.indexOf('CARD_END');
      final cardContent = text.substring(startIndex, endIndex).trim();
      final explanation = text.substring(endIndex + 'CARD_END'.length).trim();

      String sku = '';
      String name = '';
      int total = 0;
      int online = 0;
      int warehouse = 0;
      int other = 0;

      for (var line in cardContent.split('\n')) {
        line = line.trim();
        if (line.startsWith('SKU:')) {
          final rawSku = line.substring(4).trim();
          final match = RegExp(r'([A-Za-z0-9_]+)[\s\-\t]+(.*)').firstMatch(rawSku);
          if (match != null) {
            sku = match.group(1)?.trim() ?? rawSku;
            name = match.group(2)?.trim() ?? '';
          } else {
            sku = rawSku;
          }
        } else if (line.startsWith('Total Stock:')) {
          total = _extractNumber(line);
        } else if (line.contains('Online BU-3001')) {
          online = _extractNumber(line);
        } else if (line.contains('Warehouse BU-3004')) {
          warehouse = _extractNumber(line);
        } else if (line.contains('Other BU-3006')) {
          other = _extractNumber(line);
        }
      }

      return StockCardData(
        sku: sku,
        name: name,
        totalStock: total,
        onlineStock: online,
        warehouseStock: warehouse,
        otherStock: other,
        comment: explanation,
      );
    } catch (_) {
      return null;
    }
  }

  static int _extractNumber(String s) {
    final match = RegExp(r'\d+').firstMatch(s);
    return match != null ? int.parse(match.group(0)!) : 0;
  }
}

class ChatApiResponse {
  final bool success;
  final String answer;
  final StockCardData? stockCard;
  final List<ChatKpiItem> kpis;
  final ChatChartData? chart;
  final ChatTableData? table;
  final List<String> suggestions;
  final bool isError;

  const ChatApiResponse({
    required this.success,
    required this.answer,
    this.stockCard,
    this.kpis = const [],
    this.chart,
    this.table,
    this.suggestions = const [],
    this.isError = false,
  });

  factory ChatApiResponse.fromJson(Map<String, dynamic> data) {
    final rawAnswer =
        (data['answer'] ?? data['response'] ?? data['reply'] ?? data['message'])
            ?.toString() ??
        '';

    final stockJson = data['stock_card'];
    final stockCard = stockJson is Map<String, dynamic>
        ? StockCardData.fromJson(stockJson)
        : StockCardData.parse(rawAnswer);

    final kpis = (data['kpis'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(ChatKpiItem.fromJson)
        .toList();

    final chartJson = data['chart'];
    final chart = chartJson is Map<String, dynamic>
        ? ChatChartData.fromJson(chartJson)
        : null;

    final tableJson = data['table'];
    final table = tableJson is Map<String, dynamic>
        ? ChatTableData.fromJson(tableJson)
        : null;

    final suggestions = (data['suggestions'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .where((e) => e.trim().isNotEmpty)
        .toList();

    return ChatApiResponse(
      success: data['success'] != false,
      answer: rawAnswer,
      stockCard: stockCard,
      kpis: kpis,
      chart: chart != null && chart.isValid ? chart : null,
      table: table != null && table.isValid ? table : null,
      suggestions: suggestions,
      isError: data['success'] == false,
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final StockCardData? stockCard;
  final List<ChatKpiItem> kpis;
  final ChatChartData? chart;
  final ChatTableData? table;
  final List<String> suggestions;
  final bool isError;
  final String? retryQuestion;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.stockCard,
    this.kpis = const [],
    this.chart,
    this.table,
    this.suggestions = const [],
    this.isError = false,
    this.retryQuestion,
  });
}
