import 'package:flutter/material.dart';
import 'package:inventory_clean/config/app_theme.dart';
import 'package:inventory_clean/services/item_details_service.dart';
import 'package:inventory_clean/models/comment_model.dart';
import 'package:inventory_clean/widgets/item_details/comment_card.dart';
import 'package:inventory_clean/widgets/common/gradient_button.dart';

/// A widget for the comments section in item details
class CommentsSection extends StatelessWidget {
  final String itemId;
  final TextEditingController commentController;
  final VoidCallback onSaveComment;

  const CommentsSection({
    super.key,
    required this.itemId,
    required this.commentController,
    required this.onSaveComment,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Comment>>(
      stream: ItemDetailsService.getCommentsStream(itemId),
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
                Expanded(
                  child: Text(
                    'Could not load comments.',
                    style: const TextStyle(fontSize: 13, color: AppTheme.errorColor),
                  ),
                ),
              ],
            ),
          );
        }
        final comments = snapshot.data ?? [];
        return Column(
          children: [
            ...comments.reversed
                .map((comment) => CommentCard(comment: comment))
                .toList(),
            const SizedBox(height: 16),
            TextFormField(
              controller: commentController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Write a new comment...',
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            GradientButton(
              text: 'Add Comment',
              onPressed: onSaveComment,
              icon: Icons.comment,
            ),
          ],
        );
      },
    );
  }
}

