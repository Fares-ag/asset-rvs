import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:assetflow_core/assetflow_core.dart';
import 'admin_theme.dart';

/// Admin screen to create a new asset. Design matches admin shell.
class AdminAddAssetScreen extends StatefulWidget {
  const AdminAddAssetScreen({super.key});

  @override
  State<AdminAddAssetScreen> createState() => _AdminAddAssetScreenState();
}

class _AdminAddAssetScreenState extends State<AdminAddAssetScreen> {
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _statusController = TextEditingController();
  final _conditionController = TextEditingController();
  final _locationController = TextEditingController();
  final _supplierController = TextEditingController();
  final _companyController = TextEditingController();
  final _variantsController = TextEditingController();

  ItemType _itemType = ItemType.other;
  Uint8List? _imageBytes;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _statusController.dispose();
    _conditionController.dispose();
    _locationController.dispose();
    _supplierController.dispose();
    _companyController.dispose();
    _variantsController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]} ${d.year}, ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final x = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (x != null) {
        final bytes = await x.readAsBytes();
        if (mounted) setState(() => _imageBytes = bytes);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to pick image: $e')));
      }
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name is required')));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final now = DateTime.now();
      const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      final barcode = List.generate(10, (_) => chars[Random().nextInt(chars.length)]).join();
      final item = ItemModel(
        id: '',
        name: name,
        category: _categoryController.text.trim(),
        variants: _variantsController.text.trim().isEmpty ? '1 Variant' : _variantsController.text.trim(),
        supplier: _supplierController.text.trim(),
        company: _companyController.text.trim(),
        date: _formatDate(now),
        itemType: _itemType,
        isTagged: true,
        isSeenToday: false,
        isWrittenOff: false,
        qrCodeId: barcode,
        status: _statusController.text.trim().isEmpty ? null : _statusController.text.trim(),
        condition: _conditionController.text.trim().isEmpty ? null : _conditionController.text.trim(),
        location: _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
      );
      final itemId = await ItemService.createItem(item);
      String? imageUrl;
      if (_imageBytes != null && _imageBytes!.isNotEmpty) {
        try {
          imageUrl = await StorageService.uploadImageBytes(bytes: _imageBytes!, itemId: itemId);
          await ItemService.updateItem(item.copyWith(id: itemId, imageUrl: imageUrl));
        } catch (e) {
          debugPrint('Upload image failed: $e');
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Asset created successfully')));
      Navigator.of(context).pop(item.copyWith(id: itemId, imageUrl: imageUrl));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to create asset: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
          'Add asset',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AdminTheme.textPrimary),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AdminTheme.pagePaddingH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionCard(
                title: 'Basic info',
                children: [
                  _TextFieldRow(label: 'Name *', controller: _nameController, hint: 'Asset name'),
                  SizedBox(height: AdminTheme.spaceMd),
                  _TextFieldRow(label: 'Category', controller: _categoryController, hint: 'e.g. Devices'),
                  SizedBox(height: AdminTheme.spaceMd),
                  DropdownButtonFormField<ItemType>(
                    value: _itemType,
                    decoration: _inputDecoration('Type'),
                    items: ItemType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
                    onChanged: (v) => setState(() => _itemType = v ?? ItemType.other),
                  ),
                  SizedBox(height: AdminTheme.spaceMd),
                  _TextFieldRow(label: 'Status', controller: _statusController, hint: 'e.g. In use'),
                  _TextFieldRow(label: 'Condition', controller: _conditionController, hint: 'e.g. Good'),
                  _TextFieldRow(label: 'Location', controller: _locationController, hint: 'e.g. Building A'),
                ],
              ),
              SizedBox(height: AdminTheme.spaceMd),
              _SectionCard(
                title: 'Image',
                children: [
                  if (_imageBytes != null)
                    Padding(
                      padding: EdgeInsets.only(bottom: AdminTheme.spaceSm),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AdminTheme.radiusMd),
                        child: Image.memory(_imageBytes!, height: 160, width: 160, fit: BoxFit.cover),
                      ),
                    ),
                  OutlinedButton.icon(
                    onPressed: _isLoading ? null : _pickImage,
                    icon: const Icon(Icons.add_photo_alternate_outlined, size: 20),
                    label: Text(_imageBytes == null ? 'Add image' : 'Change image'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminTheme.accent,
                      side: BorderSide(color: AdminTheme.accent.withOpacity(0.6)),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AdminTheme.spaceMd),
              _SectionCard(
                title: 'Procurement (optional)',
                children: [
                  _TextFieldRow(label: 'Supplier', controller: _supplierController),
                  _TextFieldRow(label: 'Company', controller: _companyController),
                  _TextFieldRow(label: 'Variants', controller: _variantsController),
                ],
              ),
              SizedBox(height: AdminTheme.spaceLg),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: _isLoading ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AdminTheme.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMd)),
                  ),
                  child: _isLoading
                      ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Create asset'),
                ),
              ),
            ],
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

InputDecoration _inputDecoration(String label) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AdminTheme.textOnLightSecondary),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusSm)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AdminTheme.radiusSm),
      borderSide: BorderSide(color: AdminTheme.textOnLightSecondary.withOpacity(0.3)),
    ),
  );
}

class _TextFieldRow extends StatelessWidget {
  const _TextFieldRow({required this.label, required this.controller, this.hint});

  final String label;
  final TextEditingController controller;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AdminTheme.spaceMd),
      child: TextField(
        controller: controller,
        decoration: _inputDecoration(label).copyWith(hintText: hint),
        style: const TextStyle(color: AdminTheme.textOnLight, fontSize: 14),
      ),
    );
  }
}
