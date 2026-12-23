import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/app_icons.dart';
import '../../../core/app_theme.dart';
import '../../../models/chat_model.dart';

class ChatMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool showSuggestions;
  final ValueChanged<String>? onSuggestionTap;
  final ValueChanged<String>? onRetry;

  const ChatMessageBubble({
    super.key,
    required this.message,
    this.showSuggestions = false,
    this.onSuggestionTap,
    this.onRetry,
  });

  String _cleanDisplayText(String raw) {
    if (message.stockCard != null &&
        raw.contains('CARD_START') &&
        raw.contains('CARD_END')) {
      final before = raw.substring(0, raw.indexOf('CARD_START')).trim();
      final after =
          raw.substring(raw.indexOf('CARD_END') + 'CARD_END'.length).trim();
      final combined = [before, after].where((s) => s.isNotEmpty).join('\n\n');
      return combined;
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final timeStr = DateFormat('h:mm a').format(message.timestamp);
    final displayText = _cleanDisplayText(message.text);

    return Column(
      crossAxisAlignment:
          isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment:
              isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser) ...[
              Container(
                width: 30,
                height: 30,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.purpleBlueGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                decoration: BoxDecoration(
                  gradient: isUser ? AppTheme.primaryGradient : null,
                  color: isUser
                      ? null
                      : (message.isError
                          ? AppTheme.softRedBg
                          : AppTheme.cardSurface),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isUser ? 18 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 18),
                  ),
                  border: isUser
                      ? null
                      : Border.all(
                          color: message.isError
                              ? AppTheme.errorRed.withValues(alpha: 0.35)
                              : AppTheme.borderColor,
                        ),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (displayText.isNotEmpty)
                      Text(
                        displayText,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: isUser
                              ? Colors.white
                              : (message.isError
                                  ? AppTheme.errorRed
                                  : AppTheme.textPrimary),
                          fontWeight:
                              isUser ? FontWeight.w500 : FontWeight.w400,
                        ),
                      ),
                    if (message.kpis.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _buildKpisRow(message.kpis),
                    ],
                    if (message.stockCard != null) ...[
                      const SizedBox(height: 10),
                      _buildStockCard(message.stockCard!),
                    ],
                    if (message.chart != null) ...[
                      const SizedBox(height: 10),
                      _buildMiniChart(message.chart!),
                    ],
                    if (message.table != null) ...[
                      const SizedBox(height: 10),
                      _buildDataTable(message.table!),
                    ],
                    if (message.isError &&
                        message.retryQuestion != null &&
                        onRetry != null) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.errorRed,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => onRetry!(message.retryQuestion!),
                        icon: const Icon(Icons.refresh_rounded, size: 15),
                        label: const Text(
                          'Retry',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      timeStr,
                      style: TextStyle(
                        fontSize: 10,
                        color: isUser
                            ? Colors.white.withValues(alpha: 0.78)
                            : AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (!isUser && showSuggestions && message.suggestions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 38),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: message.suggestions.map((suggestion) {
                return ActionChip(
                  backgroundColor: AppTheme.softBlueBg,
                  side: BorderSide(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.25),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  avatar: const Icon(
                    Icons.auto_awesome_rounded,
                    size: 14,
                    color: AppTheme.primaryBlue,
                  ),
                  label: Text(
                    suggestion,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  onPressed: onSuggestionTap != null
                      ? () => onSuggestionTap!(suggestion)
                      : null,
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildKpisRow(List<ChatKpiItem> kpis) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: kpis.take(4).map((kpi) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: AppTheme.softBlueBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppTheme.primaryBlue.withValues(alpha: 0.16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                kpi.label,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                kpi.value,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppTheme.deepNavy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStockCard(StockCardData card) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.subtleSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppTheme.softBlueBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  AppIcons.inventory,
                  size: 16,
                  color: AppTheme.primaryBlue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.sku.isNotEmpty ? card.sku : 'SKU Stock',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.deepNavy,
                      ),
                    ),
                    if (card.name.isNotEmpty)
                      Text(
                        card.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.softGreenBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${card.totalStock} total',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.successGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _stockStatPill('Online', card.onlineStock, AppTheme.primaryBlue),
              const SizedBox(width: 6),
              _stockStatPill('Warehouse', card.warehouseStock, AppTheme.aiPurple),
              const SizedBox(width: 6),
              _stockStatPill('Other', card.otherStock, AppTheme.warningOrange),
            ],
          ),
          if (card.comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              card.comment,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppTheme.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stockStatPill(String label, int value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: AppTheme.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniChart(ChatChartData chart) {
    final maxVal = chart.values.fold<double>(
      0,
      (prev, v) => v > prev ? v : prev,
    );
    final safeMax = maxVal <= 0 ? 10.0 : maxVal * 1.2;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      decoration: BoxDecoration(
        color: AppTheme.subtleSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (chart.title.isNotEmpty) ...[
            Text(
              chart.title,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.deepNavy,
              ),
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            height: 140,
            child: chart.type == 'line'
                ? LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: safeMax,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: AppTheme.borderColor,
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: _chartTitles(chart.labels),
                      lineBarsData: [
                        LineChartBarData(
                          isCurved: true,
                          color: AppTheme.primaryBlue,
                          barWidth: 2.5,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppTheme.primaryBlue.withValues(alpha: 0.12),
                          ),
                          spots: [
                            for (int i = 0; i < chart.values.length; i++)
                              FlSpot(i.toDouble(), chart.values[i]),
                          ],
                        ),
                      ],
                    ),
                  )
                : BarChart(
                    BarChartData(
                      maxY: safeMax,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: AppTheme.borderColor,
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: _chartTitles(chart.labels),
                      barGroups: [
                        for (int i = 0; i < chart.values.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: chart.values[i],
                                width: 14,
                                color: AppTheme.primaryBlue,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  FlTitlesData _chartTitles(List<String> labels) {
    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 34,
          getTitlesWidget: (val, _) => Text(
            NumberFormat.compact().format(val),
            style: const TextStyle(fontSize: 9.5, color: AppTheme.textMuted),
          ),
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (val, _) {
            final idx = val.toInt();
            if (idx < 0 || idx >= labels.length) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                labels[idx],
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.textSecondary,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDataTable(ChatTableData table) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 34,
          dataRowMinHeight: 32,
          dataRowMaxHeight: 38,
          columnSpacing: 18,
          headingRowColor: WidgetStateProperty.all(AppTheme.subtleSurface),
          columns: table.headers
              .map(
                (h) => DataColumn(
                  label: Text(
                    h,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.deepNavy,
                    ),
                  ),
                ),
              )
              .toList(),
          rows: table.rows
              .map(
                (row) => DataRow(
                  cells: [
                    for (int i = 0; i < table.headers.length; i++)
                      DataCell(
                        Text(
                          i < row.length ? row[i] : '',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
