import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:assetflow_core/assetflow_core.dart';
import 'admin_theme.dart';
import 'admin_item_detail_screen.dart';

/// Asset life-cycle dashboard: light theme, KPI cards, and chart grid.
class AdminDashboardTab extends StatelessWidget {
  const AdminDashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AdminTheme.surfaceLight,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: AdminTheme.pagePaddingH,
          vertical: AdminTheme.pagePaddingV,
        ),
        child: StreamBuilder<List<ItemModel>>(
          stream: ItemService.getAllItemsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Padding(
                padding: EdgeInsets.all(AdminTheme.spaceXl * 2),
                child: Center(
                  child: CircularProgressIndicator(color: AdminTheme.accent),
                ),
              );
            }
            final items = snapshot.data ?? [];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.only(bottom: AdminTheme.sectionGap),
                  child: Text(
                    'Live overview of your asset inventory. Data updates automatically.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AdminTheme.textOnLightSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
                _KPIRow(items: items),
                SizedBox(height: AdminTheme.sectionGap),
                _AlertsCard(items: items),
                SizedBox(height: AdminTheme.sectionGap),
                _ChartsGrid(items: items),
                SizedBox(height: AdminTheme.sectionGap),
                _RecentAssetsCard(items: items.take(8).toList()),
                SizedBox(height: AdminTheme.spaceLg),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ─── KPI Cards (top row) ─────────────────────────────────────────────────────

class _KPIRow extends StatelessWidget {
  const _KPIRow({required this.items});

  final List<ItemModel> items;

  @override
  Widget build(BuildContext context) {
    final total = items.length;
    final inUse = items.where((i) => !i.isWrittenOff).length;
    final tagged = items.where((i) => i.isTagged).length;
    final disposed = items.where((i) => i.isWrittenOff).length;
    final inUsePct = total > 0 ? (100.0 * inUse / total).round() : 0;
    final taggedPct = total > 0 ? (100.0 * tagged / total).round() : 0;
    final disposalPct = total > 0 ? (100.0 * disposed / total).round() : 0;
    final categories = items.map((i) => i.category).where((c) => c.isNotEmpty).toSet().length;

    return Row(
      children: [
        Expanded(
          child: _KPICard(
            title: 'Total assets',
            value: '$total',
            subtitle: 'Across all users',
            color: AdminTheme.chartBlue,
          ),
        ),
        SizedBox(width: AdminTheme.spaceMd),
        Expanded(
          child: _KPICard(
            title: 'Assets in use',
            value: '$inUsePct%',
            subtitle: 'Active: $inUse',
            color: AdminTheme.chartTeal,
          ),
        ),
        SizedBox(width: AdminTheme.spaceMd),
        Expanded(
          child: _KPICard(
            title: 'Tagged',
            value: '$taggedPct%',
            subtitle: 'QR coded: $tagged',
            color: AdminTheme.operationalGreen,
          ),
        ),
        SizedBox(width: AdminTheme.spaceMd),
        Expanded(
          child: _KPICard(
            title: 'Categories',
            value: '$categories',
            subtitle: 'Distinct categories',
            color: AdminTheme.chartPurple,
          ),
        ),
        SizedBox(width: AdminTheme.spaceMd),
        Expanded(
          child: _KPICard(
            title: 'Written off',
            value: '$disposalPct%',
            subtitle: 'Disposed: $disposed',
            color: AdminTheme.liveRed,
          ),
        ),
      ],
    );
  }
}

class _KPICard extends StatelessWidget {
  const _KPICard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AdminTheme.cardPadding,
        vertical: AdminTheme.cardPadding,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AdminTheme.radiusLg),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: color.withOpacity(0.95),
            ),
          ),
          SizedBox(height: AdminTheme.spaceSm),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: AdminTheme.spaceXs),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: AdminTheme.textOnLightSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Charts grid (2x2) ────────────────────────────────────────────────────────

class _ChartsGrid extends StatelessWidget {
  const _ChartsGrid({required this.items});

  final List<ItemModel> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: Column(
            children: [
              _ChartCard(
                title: 'Assets by type',
                child: _AssetsByTypeChart(items: items),
              ),
              SizedBox(height: AdminTheme.spaceMd + 4),
              _ChartCard(
                title: 'Assets by category',
                child: _AssetsByCategoryChart(items: items),
              ),
            ],
          ),
        ),
        SizedBox(width: AdminTheme.spaceMd + 4),
        Expanded(
          flex: 1,
          child: Column(
            children: [
              _ChartCard(
                title: 'Asset state summary',
                child: _AssetStateDonutChart(items: items),
              ),
              SizedBox(height: AdminTheme.spaceMd + 4),
              _ChartCard(
                title: 'Assets by location',
                child: _AssetsByLocationChart(items: items),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AdminTheme.cardPadding),
      decoration: BoxDecoration(
        color: AdminTheme.surfaceCard,
        borderRadius: BorderRadius.circular(AdminTheme.radiusLg),
        boxShadow: AdminTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textOnLight,
            ),
          ),
          SizedBox(height: AdminTheme.spaceMd),
          SizedBox(height: 220, child: child),
        ],
      ),
    );
  }
}

// ─── Alerts (maintenance, poor condition, untagged) ─────────────────────────
class _AlertsCard extends StatelessWidget {
  const _AlertsCard({required this.items});

  final List<ItemModel> items;

  @override
  Widget build(BuildContext context) {
    final maintenance = items.where((i) {
      final s = (i.status ?? '').toLowerCase();
      return s == 'maintenance' || s == 'offline';
    }).toList();
    final poorCondition = items.where((i) {
      final c = (i.condition ?? '').toLowerCase();
      return c == 'poor' || c == 'fair';
    }).toList();
    final untagged = items.where((i) => !i.isTagged).toList();
    final hasAny = maintenance.isNotEmpty || poorCondition.isNotEmpty || untagged.isNotEmpty;

    return Container(
      padding: EdgeInsets.all(AdminTheme.cardPadding),
      decoration: BoxDecoration(
        color: AdminTheme.surfaceCard,
        borderRadius: BorderRadius.circular(AdminTheme.radiusLg),
        boxShadow: AdminTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Alerts',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AdminTheme.textOnLight,
                ),
              ),
              if (hasAny) ...[
                const Spacer(),
                Text(
                  '${maintenance.length + poorCondition.length + untagged.length} items need attention',
                  style: TextStyle(fontSize: 13, color: AdminTheme.textOnLightSecondary),
                ),
              ],
            ],
          ),
          SizedBox(height: AdminTheme.spaceMd),
          if (!hasAny)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AdminTheme.spaceSm),
              child: Text(
                'No alerts. All assets are in good standing.',
                style: TextStyle(fontSize: 14, color: AdminTheme.textOnLightSecondary),
              ),
            )
          else ...[
            if (maintenance.isNotEmpty) _AlertSection(
              title: 'Maintenance / Offline',
              count: maintenance.length,
              color: AdminTheme.maintenanceAmber,
              items: maintenance,
              onTap: (item) => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => AdminItemDetailScreen(item: item)),
              ),
            ),
            if (poorCondition.isNotEmpty) _AlertSection(
              title: 'Poor or fair condition',
              count: poorCondition.length,
              color: AdminTheme.liveRed,
              items: poorCondition,
              onTap: (item) => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => AdminItemDetailScreen(item: item)),
              ),
            ),
            if (untagged.isNotEmpty) _AlertSection(
              title: 'Untagged',
              count: untagged.length,
              color: AdminTheme.textOnLightSecondary,
              items: untagged,
              onTap: (item) => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => AdminItemDetailScreen(item: item)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AlertSection extends StatelessWidget {
  const _AlertSection({
    required this.title,
    required this.count,
    required this.color,
    required this.items,
    required this.onTap,
  });

  final String title;
  final int count;
  final Color color;
  final List<ItemModel> items;
  final void Function(ItemModel item) onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AdminTheme.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              SizedBox(width: AdminTheme.spaceSm),
              Text(
                '$title ($count)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AdminTheme.textOnLight),
              ),
            ],
          ),
          SizedBox(height: AdminTheme.spaceXs),
          ...items.take(5).map((item) => Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onTap(item),
              borderRadius: BorderRadius.circular(AdminTheme.radiusSm),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: TextStyle(fontSize: 13, color: AdminTheme.textOnLight),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 18, color: AdminTheme.textOnLightSecondary),
                  ],
                ),
              ),
            ),
          )),
          if (items.length > 5)
            Padding(
              padding: EdgeInsets.only(left: 4, top: 4),
              child: Text(
                '+ ${items.length - 5} more',
                style: TextStyle(fontSize: 12, color: AdminTheme.textOnLightSecondary),
              ),
            ),
        ],
      ),
    );
  }
}

// By type (itemType) – bar chart
class _AssetsByTypeChart extends StatelessWidget {
  const _AssetsByTypeChart({required this.items});

  final List<ItemModel> items;

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final item in items) {
      final t = item.itemType.name;
      counts[t] = (counts[t] ?? 0) + 1;
    }
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxY = entries.isEmpty ? 1.0 : entries.map((e) => e.value.toDouble()).reduce(math.max).clamp(1, double.infinity);
    final colors = [
      AdminTheme.chartBlue,
      AdminTheme.operationalGreen,
      AdminTheme.liveRed,
      AdminTheme.chartAmber,
      AdminTheme.chartTeal,
      AdminTheme.chartPurple,
      AdminTheme.textOnLightSecondary,
    ];

    if (entries.isEmpty) {
      return const Center(child: Text('No data', style: TextStyle(color: AdminTheme.textOnLightSecondary)));
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY * 1.2,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32, getTitlesWidget: (v, _) => Text('${v.toInt()}', style: const TextStyle(fontSize: 10, color: AdminTheme.textOnLightSecondary)))),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i >= 0 && i < entries.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      entries[i].key,
                      style: const TextStyle(fontSize: 10, color: AdminTheme.textOnLightSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }
                return const SizedBox();
              },
              reservedSize: 36,
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (_) => FlLine(color: AdminTheme.textOnLightSecondary.withOpacity(0.2))),
        borderData: FlBorderData(show: false),
        barGroups: entries.asMap().entries.map((e) {
          final i = e.key;
          final entry = e.value;
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: entry.value.toDouble(),
                color: colors[i % colors.length],
                width: 24,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ],
          );
        }).toList(),
      ),
      duration: const Duration(milliseconds: 200),
    );
  }
}

// By category – bar chart (normalize so "device" and "Devices" merge)
class _AssetsByCategoryChart extends StatelessWidget {
  const _AssetsByCategoryChart({required this.items});

  final List<ItemModel> items;

  static String _displayCategory(String raw) {
    if (raw.isEmpty) return 'No category';
    final t = raw.trim();
    if (t.isEmpty) return 'No category';
    return t.length > 1 ? '${t[0].toUpperCase()}${t.substring(1).toLowerCase()}' : t.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    final displayNames = <String, String>{};
    for (final item in items) {
      final raw = item.category.trim();
      final key = raw.isEmpty ? '__unset__' : raw.toLowerCase();
      counts[key] = (counts[key] ?? 0) + 1;
      displayNames[key] ??= raw.isEmpty ? 'No category' : _displayCategory(raw);
    }
    final entries = counts.entries
        .map((e) => MapEntry(displayNames[e.key]!, e.value))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = entries.take(6).toList();
    final maxY = top.isEmpty ? 1.0 : top.map((e) => e.value.toDouble()).reduce(math.max).clamp(1, double.infinity);

    if (top.isEmpty) {
      return const Center(child: Text('No data', style: TextStyle(color: AdminTheme.textOnLightSecondary)));
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY * 1.2,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32, getTitlesWidget: (v, _) => Text('${v.toInt()}', style: const TextStyle(fontSize: 10, color: AdminTheme.textOnLightSecondary)))),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i >= 0 && i < top.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      top[i].key,
                      style: const TextStyle(fontSize: 10, color: AdminTheme.textOnLightSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }
                return const SizedBox();
              },
              reservedSize: 36,
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (_) => FlLine(color: AdminTheme.textOnLightSecondary.withOpacity(0.2))),
        borderData: FlBorderData(show: false),
        barGroups: top.asMap().entries.map((e) {
          return BarChartGroupData(
            x: e.key,
            barRods: [
              BarChartRodData(
                toY: e.value.value.toDouble(),
                color: AdminTheme.chartTeal.withOpacity(0.85),
                width: 24,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ],
          );
        }).toList(),
      ),
      duration: const Duration(milliseconds: 200),
    );
  }
}

// State summary – donut (In use / Written off); only non-zero segments shown
class _AssetStateDonutChart extends StatelessWidget {
  const _AssetStateDonutChart({required this.items});

  final List<ItemModel> items;

  @override
  Widget build(BuildContext context) {
    final inUse = items.where((i) => !i.isWrittenOff).length;
    final disposed = items.where((i) => i.isWrittenOff).length;
    final total = inUse + disposed;
    if (total == 0) {
      return const Center(child: Text('No data', style: TextStyle(color: AdminTheme.textOnLightSecondary)));
    }

    final sections = <PieChartSectionData>[];
    if (inUse > 0) {
      sections.add(PieChartSectionData(
        value: inUse.toDouble(),
        title: '$inUse',
        color: AdminTheme.chartBlue,
        radius: 48,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
      ));
    }
    if (disposed > 0) {
      sections.add(PieChartSectionData(
        value: disposed.toDouble(),
        title: '$disposed',
        color: AdminTheme.liveRed,
        radius: 48,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
      ));
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            sections: sections,
            centerSpaceRadius: 36,
            sectionsSpace: sections.length > 1 ? 2 : 0,
          ),
          duration: const Duration(milliseconds: 200),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$total',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AdminTheme.textOnLight),
            ),
            const Text('Total', style: TextStyle(fontSize: 11, color: AdminTheme.textOnLightSecondary)),
          ],
        ),
        Positioned(
          left: 0,
          bottom: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LegendDot(color: AdminTheme.chartBlue),
              const SizedBox(width: 6),
              Text('In use${inUse > 0 ? ' ($inUse)' : ''}', style: const TextStyle(fontSize: 11, color: AdminTheme.textOnLightSecondary)),
            ],
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LegendDot(color: AdminTheme.liveRed),
              const SizedBox(width: 6),
              Text('Disposed${disposed > 0 ? ' ($disposed)' : ''}', style: const TextStyle(fontSize: 11, color: AdminTheme.textOnLightSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

// By location – bar chart
class _AssetsByLocationChart extends StatelessWidget {
  const _AssetsByLocationChart({required this.items});

  final List<ItemModel> items;

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final item in items) {
      final raw = (item.location ?? '').trim();
      final key = raw.isEmpty ? '__unset__' : raw;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final entries = counts.entries
        .map((e) => MapEntry(e.key == '__unset__' ? 'No location set' : e.key, e.value))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = entries.take(5).toList();
    final maxY = top.isEmpty ? 1.0 : top.map((e) => e.value.toDouble()).reduce(math.max).clamp(1, double.infinity);

    if (top.isEmpty) {
      return const Center(child: Text('No data', style: TextStyle(color: AdminTheme.textOnLightSecondary)));
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY * 1.2,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32, getTitlesWidget: (v, _) => Text('${v.toInt()}', style: const TextStyle(fontSize: 10, color: AdminTheme.textOnLightSecondary)))),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i >= 0 && i < top.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      top[i].key,
                      style: const TextStyle(fontSize: 10, color: AdminTheme.textOnLightSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }
                return const SizedBox();
              },
              reservedSize: 40,
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (_) => FlLine(color: AdminTheme.textOnLightSecondary.withOpacity(0.2))),
        borderData: FlBorderData(show: false),
        barGroups: top.asMap().entries.map((e) {
          return BarChartGroupData(
            x: e.key,
            barRods: [
              BarChartRodData(
                toY: e.value.value.toDouble(),
                color: AdminTheme.chartPurple.withOpacity(0.85),
                width: 24,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ],
          );
        }).toList(),
      ),
      duration: const Duration(milliseconds: 200),
    );
  }
}

// ─── Recent assets list ──────────────────────────────────────────────────────

class _RecentAssetsCard extends StatelessWidget {
  const _RecentAssetsCard({required this.items});

  final List<ItemModel> items;

  static String _subtitleFor(ItemModel item) {
    final parts = <String>[];
    if (item.category.isNotEmpty) parts.add(item.category);
    if (item.status != null && item.status!.isNotEmpty) parts.add(item.status!);
    if (item.location != null && item.location!.isNotEmpty) parts.add(item.location!);
    if (item.condition != null && item.condition!.isNotEmpty) parts.add('Condition: ${item.condition}');
    if (item.date.isNotEmpty) parts.add('Added ${item.date}');
    return parts.isEmpty ? 'No details' : parts.join(' · ');
  }

  static IconData _iconForType(ItemType type) {
    switch (type) {
      case ItemType.laptop:
        return Icons.laptop_mac;
      case ItemType.monitor:
        return Icons.monitor;
      case ItemType.tablet:
        return Icons.tablet_mac;
      case ItemType.keyboard:
        return Icons.keyboard;
      case ItemType.webcam:
        return Icons.videocam;
      case ItemType.furniture:
        return Icons.chair;
      case ItemType.other:
        return Icons.inventory_2_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AdminTheme.cardPadding),
      decoration: BoxDecoration(
        color: AdminTheme.surfaceCard,
        borderRadius: BorderRadius.circular(AdminTheme.radiusLg),
        boxShadow: AdminTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Recent assets',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AdminTheme.textOnLight,
                ),
              ),
              if (items.isNotEmpty) ...[
                const Spacer(),
                Text(
                  '${items.length} items',
                  style: TextStyle(
                    fontSize: 13,
                    color: AdminTheme.textOnLightSecondary,
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: AdminTheme.spaceMd),
          if (items.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(AdminTheme.spaceLg),
                child: Text(
                  'No assets yet',
                  style: TextStyle(fontSize: 14, color: AdminTheme.textOnLightSecondary),
                ),
              ),
            )
          else
            ...items.map((item) {
              final subtitle = _subtitleFor(item);
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AdminItemDetailScreen(item: item),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(AdminTheme.radiusMd),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: AdminTheme.spaceSm,
                      horizontal: AdminTheme.spaceXs,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _RecentAssetAvatar(item: item),
                        SizedBox(width: AdminTheme.spaceMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AdminTheme.textOnLight,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.35,
                                  color: AdminTheme.textOnLightSecondary,
                                ),
                              ),
                              if (item.isTagged || item.isWrittenOff) ...[
                                SizedBox(height: AdminTheme.spaceXs),
                                Wrap(
                                  spacing: AdminTheme.spaceXs,
                                  runSpacing: 4,
                                  children: [
                                    if (item.isTagged)
                                      _InfoChip(
                                        label: 'Tagged',
                                        color: AdminTheme.operationalGreen,
                                      ),
                                    if (item.isWrittenOff)
                                      _InfoChip(
                                        label: 'Written off',
                                        color: AdminTheme.liveRed,
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(width: AdminTheme.spaceSm),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AdminTheme.textOnLightSecondary.withOpacity(0.7),
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AdminTheme.radiusSm),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}

class _RecentAssetAvatar extends StatelessWidget {
  const _RecentAssetAvatar({required this.item});

  final ItemModel item;

  @override
  Widget build(BuildContext context) {
    final hasImage = item.imageUrl != null && item.imageUrl!.isNotEmpty;
    return SizedBox(
      width: 44,
      height: 44,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AdminTheme.radiusMd),
        child: hasImage
            ? Image.network(
                item.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _iconAvatar(),
              )
            : _iconAvatar(),
      ),
    );
  }

  Widget _iconAvatar() {
    return Container(
      color: AdminTheme.accent.withOpacity(0.12),
      child: Icon(
        _RecentAssetsCard._iconForType(item.itemType),
        color: AdminTheme.accent,
        size: 22,
      ),
    );
  }
}
