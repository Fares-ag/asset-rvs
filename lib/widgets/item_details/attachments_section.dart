import 'package:flutter/material.dart';
import 'package:inventory_clean/config/app_theme.dart';
import 'package:inventory_clean/services/item_details_service.dart';
import 'package:inventory_clean/models/attachment_model.dart';
import 'package:inventory_clean/widgets/item_details/attachment_card.dart';
import 'package:inventory_clean/widgets/common/gradient_button.dart';

/// A widget for the attachments section in item details
class AttachmentsSection extends StatelessWidget {
  final String itemId;
  final VoidCallback onAddAttachment;

  const AttachmentsSection({
    super.key,
    required this.itemId,
    required this.onAddAttachment,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Attachment>>(
      stream: ItemDetailsService.getAttachmentsStream(itemId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2))),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                Icon(Icons.error_outline, size: 20, color: AppTheme.errorColor),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Could not load attachments.',
                    style: TextStyle(fontSize: 13, color: AppTheme.errorColor),
                  ),
                ),
              ],
            ),
          );
        }
        final attachments = snapshot.data ?? [];
        return Column(
          children: [
            ...attachments
                .map((attachment) => AttachmentCard(attachment: attachment))
                .toList(),
            const SizedBox(height: 16),
            GradientButton(
              text: 'Add Attachment',
              onPressed: onAddAttachment,
              icon: Icons.attachment,
            ),
          ],
        );
      },
    );
  }
}

