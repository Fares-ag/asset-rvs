import 'package:flutter/material.dart';
import 'package:inventory_clean/config/app_theme.dart';
import 'package:inventory_clean/services/item_details_service.dart';
import 'package:inventory_clean/widgets/item_details/item_issue_card.dart';
import 'package:inventory_clean/widgets/common/gradient_button.dart';
import 'package:inventory_clean/models/issue_model.dart';

/// A widget for the issues section in item details
class IssuesSection extends StatelessWidget {
  final String itemId;
  final VoidCallback onRaiseIssue;

  const IssuesSection({
    super.key,
    required this.itemId,
    required this.onRaiseIssue,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Issue>>(
      stream: ItemDetailsService.getIssuesStream(itemId),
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
                    'Could not load issues.',
                    style: const TextStyle(fontSize: 13, color: AppTheme.errorColor),
                  ),
                ),
              ],
            ),
          );
        }
        final reportedIssues = snapshot.data ?? [];
        return Column(
          children: [
            ...reportedIssues
                .map((issue) => ItemIssueCard(issue: issue))
                .toList(),
            const SizedBox(height: 16),
            GradientButton(
              text: 'Add New Issue',
              onPressed: onRaiseIssue,
              icon: Icons.warning_amber,
            ),
          ],
        );
      },
    );
  }
}

