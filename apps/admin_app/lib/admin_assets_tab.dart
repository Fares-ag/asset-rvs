import 'package:flutter/material.dart';
import 'package:assetflow_core/assetflow_core.dart';
import 'admin_theme.dart';
import 'admin_item_detail_screen.dart';
import 'admin_add_asset_screen.dart';

/// Assets tab: full table with search, filters, and row actions.
class AdminAssetsTab extends StatefulWidget {
  const AdminAssetsTab({super.key});

  @override
  State<AdminAssetsTab> createState() => _AdminAssetsTabState();
}

class _AdminAssetsTabState extends State<AdminAssetsTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _filter = 'all'; // all, tagged, written_off
  final Set<String> _selectedIds = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AdminTheme.surfaceLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AdminTheme.pagePaddingH,
              AdminTheme.pagePaddingV,
              AdminTheme.pagePaddingH,
              AdminTheme.spaceMd,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StreamBuilder<List<ItemModel>>(
                  stream: ItemService.getAllItemsStream(),
                  builder: (context, snapshot) {
                    final all = snapshot.data ?? [];
                    final total = all.length;
                    final tagged = all.where((i) => i.isTagged).length;
                    final writtenOff = all.where((i) => i.isWrittenOff).length;
                    return Padding(
                      padding: EdgeInsets.only(bottom: AdminTheme.spaceMd),
                      child: Text(
                        total == 0
                            ? 'No assets in the system yet.'
                            : '$total asset${total == 1 ? '' : 's'} · $tagged tagged · $writtenOff written off',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AdminTheme.textOnLightSecondary,
                          height: 1.4,
                        ),
                      ),
                    );
                  },
                ),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AdminTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMd),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                          decoration: InputDecoration(
                            hintText: 'Search by name, category, location...',
                            hintStyle: const TextStyle(color: AdminTheme.textOnLightSecondary, fontSize: 14),
                            prefixIcon: const Icon(Icons.search_rounded, color: AdminTheme.textOnLightSecondary, size: 22),
                            filled: true,
                            fillColor: Colors.transparent,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: AdminTheme.spaceMd, vertical: 14),
                          ),
                          style: const TextStyle(color: AdminTheme.textOnLight, fontSize: 14),
                        ),
                      ),
                    ),
                    SizedBox(width: AdminTheme.spaceMd - 4),
                    _FilterChip(label: 'All', selected: _filter == 'all', onTap: () => setState(() => _filter = 'all')),
                    SizedBox(width: AdminTheme.spaceSm),
                    _FilterChip(label: 'Tagged', selected: _filter == 'tagged', onTap: () => setState(() => _filter = 'tagged')),
                    SizedBox(width: AdminTheme.spaceSm),
                    _FilterChip(label: 'Written off', selected: _filter == 'written_off', onTap: () => setState(() => _filter = 'written_off')),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () async {
                        final result = await Navigator.of(context).push<ItemModel>(
                          MaterialPageRoute(builder: (_) => const AdminAddAssetScreen()),
                        );
                        if (result != null) setState(() {});
                      },
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text('Add asset'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AdminTheme.accent,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: AdminTheme.spaceMd, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ItemModel>>(
              stream: ItemService.getAllItemsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: AdminTheme.accent));
                }
                final all = snapshot.data ?? [];
                var list = all.where((i) {
                  if (_filter == 'tagged' && !i.isTagged) return false;
                  if (_filter == 'written_off' && !i.isWrittenOff) return false;
                  if (_searchQuery.isEmpty) return true;
                  final q = _searchQuery;
                  return i.name.toLowerCase().contains(q) ||
                      i.category.toLowerCase().contains(q) ||
                      (i.location?.toLowerCase().contains(q) ?? false) ||
                      (i.status?.toLowerCase().contains(q) ?? false) ||
                      (i.qrCodeId?.toLowerCase().contains(q) ?? false);
                }).toList();

                if (list.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 56, color: AdminTheme.textOnLightSecondary.withOpacity(0.5)),
                        SizedBox(height: AdminTheme.spaceMd),
                        Text(
                          all.isEmpty ? 'No assets in the system' : 'No assets match your filters',
                          style: const TextStyle(fontSize: 15, color: AdminTheme.textOnLightSecondary),
                        ),
                        if (all.isNotEmpty && (_searchQuery.isNotEmpty || _filter != 'all'))
                          Padding(
                            padding: EdgeInsets.only(top: AdminTheme.spaceSm),
                            child: Text(
                              'Try clearing the search or switching to "All".',
                              style: TextStyle(fontSize: 13, color: AdminTheme.textOnLightSecondary.withOpacity(0.8)),
                            ),
                          ),
                      ],
                    ),
                  );
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      padding: EdgeInsets.fromLTRB(AdminTheme.pagePaddingH, 0, AdminTheme.pagePaddingH, AdminTheme.pagePaddingV),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: IntrinsicWidth(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                            if (_selectedIds.isNotEmpty) _BulkActionBar(
                              count: _selectedIds.length,
                              items: list.where((i) => _selectedIds.contains(i.id)).toList(),
                              onMarkWrittenOff: () async {
                                for (final id in _selectedIds) {
                                  try {
                                    final item = list.firstWhere((i) => i.id == id);
                                    if (!item.isWrittenOff) await _toggleWrittenOff(item);
                                  } catch (_) {}
                                }
                                setState(() => _selectedIds.clear());
                              },
                              onRestore: () async {
                                for (final id in _selectedIds) {
                                  try {
                                    final item = list.firstWhere((i) => i.id == id);
                                    if (item.isWrittenOff) await _toggleWrittenOff(item);
                                  } catch (_) {}
                                }
                                setState(() => _selectedIds.clear());
                              },
                              onClearSelection: () => setState(() => _selectedIds.clear()),
                            ),
                            ConstrainedBox(
                              constraints: BoxConstraints(minWidth: constraints.maxWidth),
                              child: _AssetsTable(
                                items: list,
                                selectedIds: _selectedIds,
                                onToggleSelection: (id) {
                                  setState(() {
                                    if (_selectedIds.contains(id)) _selectedIds.remove(id);
                                    else _selectedIds.add(id);
                                  });
                                },
                                onToggleSelectAll: (selected) {
                                  setState(() {
                                    if (selected == true) _selectedIds.addAll(list.map((e) => e.id));
                                    else _selectedIds.clear();
                                  });
                                },
                                onView: (item) {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => AdminItemDetailScreen(item: item),
                                    ),
                                  );
                                },
                                onEdit: (item) => _showEditDialog(context, item),
                                onDelete: (item) => _showDeleteConfirm(context, item),
                                onToggleWrittenOff: (item) => _toggleWrittenOff(item),
                              ),
                            ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static void _showEditDialog(BuildContext context, ItemModel item) {
    final nameController = TextEditingController(text: item.name);
    final categoryController = TextEditingController(text: item.category);
    final statusController = TextEditingController(text: item.status ?? '');
    final conditionController = TextEditingController(text: item.condition ?? '');
    final locationController = TextEditingController(text: item.location ?? '');
    bool writtenOff = item.isWrittenOff;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Edit Asset'),
            content: SingleChildScrollView(
              child: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: categoryController,
                      decoration: const InputDecoration(labelText: 'Category'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: statusController,
                      decoration: const InputDecoration(labelText: 'Status'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: conditionController,
                      decoration: const InputDecoration(labelText: 'Condition'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: locationController,
                      decoration: const InputDecoration(labelText: 'Location'),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('Written off'),
                      value: writtenOff,
                      onChanged: (v) => setState(() => writtenOff = v),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  final updated = item.copyWith(
                    name: nameController.text.trim().isEmpty ? item.name : nameController.text.trim(),
                    category: categoryController.text.trim().isEmpty ? item.category : categoryController.text.trim(),
                    status: statusController.text.trim().isEmpty ? null : statusController.text.trim(),
                    condition: conditionController.text.trim().isEmpty ? null : conditionController.text.trim(),
                    location: locationController.text.trim().isEmpty ? null : locationController.text.trim(),
                    isWrittenOff: writtenOff,
                  );
                  try {
                    await ItemService.updateItem(updated);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Asset updated')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed: $e')),
                      );
                    }
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  static void _showDeleteConfirm(BuildContext context, ItemModel item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Asset'),
        content: Text(
          'Permanently delete "${item.name}"? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.errorColor),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ItemService.deleteItem(item.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Asset deleted')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed: $e')),
                  );
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleWrittenOff(ItemModel item) async {
    try {
      await ItemService.updateItem(
        item.copyWith(isWrittenOff: !item.isWrittenOff),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              item.isWrittenOff ? 'Asset restored' : 'Marked as written off',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e')),
        );
      }
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AdminTheme.accent.withOpacity(0.12) : AdminTheme.surfaceCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AdminTheme.accent : const Color(0xFFE2E8F0),
            ),
            boxShadow: selected ? null : [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 1))],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? AdminTheme.accent : AdminTheme.textOnLightSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _BulkActionBar extends StatelessWidget {
  const _BulkActionBar({
    required this.count,
    required this.items,
    required this.onMarkWrittenOff,
    required this.onRestore,
    required this.onClearSelection,
  });

  final int count;
  final List<ItemModel> items;
  final VoidCallback onMarkWrittenOff;
  final VoidCallback onRestore;
  final VoidCallback onClearSelection;

  @override
  Widget build(BuildContext context) {
    final anyWrittenOff = items.any((i) => i.isWrittenOff);
    final anyNotWrittenOff = items.any((i) => !i.isWrittenOff);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: AdminTheme.spaceMd, vertical: AdminTheme.spaceSm),
      margin: EdgeInsets.only(bottom: AdminTheme.spaceSm),
      decoration: BoxDecoration(
        color: AdminTheme.accent.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AdminTheme.radiusMd),
        border: Border.all(color: AdminTheme.accent.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Text(
            '$count selected',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AdminTheme.textOnLight),
          ),
          SizedBox(width: AdminTheme.spaceMd),
          if (anyNotWrittenOff)
            TextButton(
              onPressed: onMarkWrittenOff,
              child: const Text('Mark written off'),
              style: TextButton.styleFrom(foregroundColor: AdminTheme.maintenanceAmber),
            ),
          if (anyWrittenOff)
            TextButton(
              onPressed: onRestore,
              child: const Text('Restore'),
              style: TextButton.styleFrom(foregroundColor: AdminTheme.operationalGreen),
            ),
          const Spacer(),
          TextButton(
            onPressed: onClearSelection,
            child: const Text('Clear selection'),
            style: TextButton.styleFrom(foregroundColor: AdminTheme.textOnLightSecondary),
          ),
        ],
      ),
    );
  }
}

class _AssetsTable extends StatelessWidget {
  const _AssetsTable({
    required this.items,
    required this.selectedIds,
    required this.onToggleSelection,
    required this.onToggleSelectAll,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleWrittenOff,
  });

  final List<ItemModel> items;
  final Set<String> selectedIds;
  final ValueChanged<String> onToggleSelection;
  final ValueChanged<bool?> onToggleSelectAll;
  final ValueChanged<ItemModel> onView;
  final ValueChanged<ItemModel> onEdit;
  final ValueChanged<ItemModel> onDelete;
  final ValueChanged<ItemModel> onToggleWrittenOff;

  static Widget _cellText(String? value) {
    final v = value ?? '';
    final isEmpty = v.isEmpty || v == '—';
    return Text(
      isEmpty ? '—' : v,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 13,
        color: isEmpty ? AdminTheme.textOnLightSecondary.withOpacity(0.6) : AdminTheme.textOnLight,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AdminTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
          headingRowHeight: 52,
          dataRowMinHeight: 48,
          dataRowMaxHeight: 56,
          headingTextStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AdminTheme.textOnLightSecondary,
            letterSpacing: 0.3,
          ),
          dataTextStyle: const TextStyle(fontSize: 13, color: AdminTheme.textOnLight),
          columnSpacing: 24,
          horizontalMargin: 20,
          columns: [
            DataColumn(
              label: Checkbox(
                value: items.isEmpty
                    ? false
                    : (selectedIds.length == items.length
                        ? true
                        : (selectedIds.isEmpty ? false : null)),
                tristate: true,
                onChanged: items.isEmpty ? null : (v) => onToggleSelectAll(v),
                activeColor: AdminTheme.accent,
              ),
            ),
            const DataColumn(label: Text('Image')),
            const DataColumn(label: Text('Name')),
            DataColumn(label: Text('Category')),
            DataColumn(label: Text('Type')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Condition')),
            DataColumn(label: Text('Location')),
            DataColumn(label: Text('Tagged')),
            DataColumn(label: Text('Written off')),
            const DataColumn(label: Text('Owner')),
            const DataColumn(label: Text('Actions')),
          ],
          rows: items.map((item) {
            return DataRow(
              cells: [
                DataCell(
                  Checkbox(
                    value: selectedIds.contains(item.id),
                    onChanged: (_) => onToggleSelection(item.id),
                    activeColor: AdminTheme.accent,
                  ),
                ),
                DataCell(_AssetThumbnail(imageUrl: item.imageUrl)),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 180),
                    child: Text(
                      item.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w500, color: AdminTheme.textOnLight),
                    ),
                  ),
                ),
                DataCell(ConstrainedBox(constraints: const BoxConstraints(maxWidth: 100), child: _cellText(item.category))),
                DataCell(_cellText(item.itemType.name)),
                DataCell(ConstrainedBox(constraints: const BoxConstraints(maxWidth: 90), child: _cellText(item.status))),
                DataCell(ConstrainedBox(constraints: const BoxConstraints(maxWidth: 90), child: _cellText(item.condition))),
                DataCell(ConstrainedBox(constraints: const BoxConstraints(maxWidth: 120), child: _cellText(item.location))),
                DataCell(
                  item.isTagged
                      ? const Icon(Icons.check_circle_rounded, color: AdminTheme.operationalGreen, size: 20)
                      : Icon(Icons.cancel_outlined, size: 18, color: AdminTheme.textOnLightSecondary.withOpacity(0.5)),
                ),
                DataCell(
                  item.isWrittenOff
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AdminTheme.liveRed.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('Yes', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AdminTheme.liveRed)),
                        )
                      : Text('No', style: TextStyle(fontSize: 13, color: AdminTheme.textOnLightSecondary.withOpacity(0.7))),
                ),
                DataCell(
                  Tooltip(
                    message: item.userId ?? '—',
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 88),
                      child: Text(
                        item.userId != null ? '${item.userId!.substring(0, 6)}…' : '—',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: AdminTheme.textOnLightSecondary.withOpacity(0.8), fontFamily: 'monospace'),
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.visibility_outlined, size: 20),
                        tooltip: 'View',
                        onPressed: () => onView(item),
                        style: IconButton.styleFrom(foregroundColor: AdminTheme.accent, padding: const EdgeInsets.all(6)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        tooltip: 'Edit',
                        onPressed: () => onEdit(item),
                        style: IconButton.styleFrom(foregroundColor: AdminTheme.textOnLightSecondary, padding: const EdgeInsets.all(6)),
                      ),
                      IconButton(
                        icon: Icon(item.isWrittenOff ? Icons.restore_rounded : Icons.delete_outline_rounded, size: 20),
                        tooltip: item.isWrittenOff ? 'Restore' : 'Mark written off',
                        onPressed: () => onToggleWrittenOff(item),
                        style: IconButton.styleFrom(foregroundColor: AdminTheme.maintenanceAmber, padding: const EdgeInsets.all(6)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_forever_rounded, size: 20),
                        tooltip: 'Delete',
                        onPressed: () => onDelete(item),
                        style: IconButton.styleFrom(foregroundColor: AdminTheme.liveRed, padding: const EdgeInsets.all(6)),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _AssetThumbnail extends StatelessWidget {
  const _AssetThumbnail({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AdminTheme.textOnLightSecondary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AdminTheme.radiusSm),
        ),
        child: Icon(Icons.image_not_supported_outlined, size: 20, color: AdminTheme.textOnLightSecondary.withOpacity(0.5)),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AdminTheme.radiusSm),
      child: Image.network(
        imageUrl!,
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AdminTheme.textOnLightSecondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AdminTheme.radiusSm),
          ),
          child: Icon(Icons.broken_image_outlined, size: 20, color: AdminTheme.textOnLightSecondary.withOpacity(0.5)),
        ),
      ),
    );
  }
}
