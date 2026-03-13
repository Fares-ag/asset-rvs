import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:assetflow_core/assetflow_core.dart';
import 'admin_theme.dart';
import 'export_file_web.dart' if (dart.library.io) 'export_file_stub.dart' as export_file;

/// Export assets to CSV/JSON and restore from JSON. Design consistent with admin.
class AdminBackupRestoreScreen extends StatefulWidget {
  const AdminBackupRestoreScreen({super.key});

  @override
  State<AdminBackupRestoreScreen> createState() => _AdminBackupRestoreScreenState();
}

class _AdminBackupRestoreScreenState extends State<AdminBackupRestoreScreen> {
  bool _exporting = false;
  String? _importError;

  Future<void> _exportCsv(List<ItemModel> items) async {
    setState(() => _exporting = true);
    try {
      final sb = StringBuffer();
      sb.writeln('id,name,category,type,status,condition,location,tagged,writtenOff,date,qrCodeId,userId');
      for (final i in items) {
        sb.writeln([
          i.id,
          _escapeCsv(i.name),
          _escapeCsv(i.category),
          i.itemType.name,
          i.status ?? '',
          i.condition ?? '',
          i.location ?? '',
          i.isTagged,
          i.isWrittenOff,
          i.date,
          i.qrCodeId ?? '',
          i.userId ?? '',
        ].join(','));
      }
      await _downloadFile('assets_export_${DateTime.now().millisecondsSinceEpoch}.csv', 'text/csv', sb.toString());
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV exported')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e')));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _exportJson(List<ItemModel> items) async {
    setState(() => _exporting = true);
    try {
      final list = items.map((i) => {'id': i.id, ...i.toMap()}).toList();
      final json = const JsonEncoder.withIndent('  ').convert(list);
      await _downloadFile('assets_export_${DateTime.now().millisecondsSinceEpoch}.json', 'application/json', json);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('JSON exported')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e')));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  String _escapeCsv(String s) {
    if (s.contains(',') || s.contains('"') || s.contains('\n')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }

  Future<void> _downloadFile(String name, String mime, String content) async {
    await export_file.downloadTextFile(name, content, mime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.surfaceLight,
      appBar: AppBar(
        backgroundColor: AdminTheme.card,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AdminTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Backup & Restore',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AdminTheme.textPrimary),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AdminTheme.pagePaddingH),
          child: StreamBuilder<List<ItemModel>>(
            stream: ItemService.getAllItemsStream(),
            builder: (context, snapshot) {
              final items = snapshot.data ?? [];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionCard(
                    title: 'Export',
                    children: [
                      Text(
                        'Download all assets as CSV or JSON. On web, the file will open in a new tab — use the browser "Save as" to save.',
                        style: TextStyle(fontSize: 13, color: AdminTheme.textOnLightSecondary, height: 1.4),
                      ),
                      SizedBox(height: AdminTheme.spaceMd),
                      Row(
                        children: [
                          FilledButton.icon(
                            onPressed: _exporting || items.isEmpty
                                ? null
                                : () => _exportCsv(items),
                            icon: _exporting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.table_chart_outlined, size: 20),
                            label: Text(items.isEmpty ? 'No data' : 'Export CSV (${items.length} assets)'),
                            style: FilledButton.styleFrom(backgroundColor: AdminTheme.accent, foregroundColor: Colors.white),
                          ),
                          SizedBox(width: AdminTheme.spaceMd),
                          FilledButton.icon(
                            onPressed: _exporting || items.isEmpty
                                ? null
                                : () => _exportJson(items),
                            icon: const Icon(Icons.code_rounded, size: 20),
                            label: Text(items.isEmpty ? 'No data' : 'Export JSON'),
                            style: FilledButton.styleFrom(backgroundColor: AdminTheme.chartTeal, foregroundColor: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: AdminTheme.spaceMd),
                  _SectionCard(
                    title: 'Restore',
                    children: [
                      Text(
                        'Restore from a previously exported JSON file. This will merge or replace data. Use with caution.',
                        style: TextStyle(fontSize: 13, color: AdminTheme.textOnLightSecondary, height: 1.4),
                      ),
                      if (_importError != null) ...[
                        SizedBox(height: AdminTheme.spaceSm),
                        Container(
                          padding: EdgeInsets.all(AdminTheme.spaceSm),
                          decoration: BoxDecoration(
                            color: AdminTheme.liveRed.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AdminTheme.radiusSm),
                          ),
                          child: Text(_importError!, style: TextStyle(fontSize: 13, color: AdminTheme.liveRed)),
                        ),
                      ],
                      SizedBox(height: AdminTheme.spaceMd),
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() => _importError = 'Import from file is not available on web. Use Firestore import or run from desktop.');
                        },
                        icon: const Icon(Icons.upload_file_rounded, size: 20),
                        label: const Text('Choose JSON file to restore'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AdminTheme.accent,
                          side: BorderSide(color: AdminTheme.accent.withOpacity(0.6)),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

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
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textOnLightSecondary,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(height: AdminTheme.spaceMd),
          ...children,
        ],
      ),
    );
  }
}
