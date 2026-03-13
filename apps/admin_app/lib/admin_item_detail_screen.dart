import 'package:flutter/material.dart';
import 'package:assetflow_core/assetflow_core.dart';
import 'admin_theme.dart';

/// Full item detail for admin app: all fields, grouped into sections.
class AdminItemDetailScreen extends StatelessWidget {
  final ItemModel item;

  const AdminItemDetailScreen({super.key, required this.item});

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
        title: Text(
          item.name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AdminTheme.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AdminTheme.pagePaddingH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (item.imageUrl != null && item.imageUrl!.isNotEmpty) ...[
                _AssetImageSection(imageUrl: item.imageUrl!),
                SizedBox(height: AdminTheme.spaceMd),
              ],
              _SectionCard(
                title: 'Overview',
                children: [
                  _InfoRow('Category', item.category),
                  _InfoRow('Type', item.itemType.name),
                  _InfoRow('Status', item.status ?? '—'),
                  _InfoRow('Condition', item.condition ?? '—'),
                  _InfoRow('Location', item.location ?? '—'),
                  _InfoRow('Tagged', item.isTagged ? 'Yes' : 'No'),
                  _InfoRow('Written off', item.isWrittenOff ? 'Yes' : 'No'),
                ],
              ),
              SizedBox(height: AdminTheme.spaceMd),
              _SectionCard(
                title: 'Identification & ownership',
                children: [
                  if (item.qrCodeId != null) _InfoRow('QR Code ID', item.qrCodeId!),
                  _InfoRow('Asset ID', item.id),
                  _InfoRow('Owner (user ID)', item.userId ?? '—'),
                ],
              ),
              if (item.supplier.isNotEmpty || item.company.isNotEmpty || item.variants.isNotEmpty || item.date.isNotEmpty) ...[
                SizedBox(height: AdminTheme.spaceMd),
                _SectionCard(
                  title: 'Procurement & details',
                  children: [
                    if (item.date.isNotEmpty) _InfoRow('Date added', item.date),
                    if (item.supplier.isNotEmpty) _InfoRow('Supplier', item.supplier),
                    if (item.company.isNotEmpty) _InfoRow('Company', item.company),
                    if (item.variants.isNotEmpty) _InfoRow('Variants', item.variants),
                    if (item.utilization != null) _InfoRow('Utilization', '${item.utilization}%'),
                    if (item.nextEventDate != null && item.nextEventDate!.isNotEmpty) _InfoRow('Next event', item.nextEventDate!),
                  ],
                ),
              ],
              SizedBox(height: AdminTheme.spaceMd),
              _ItemIssuesSection(itemId: item.id),
              SizedBox(height: AdminTheme.spaceMd),
              _ItemHistorySection(itemId: item.id),
              SizedBox(height: AdminTheme.spaceMd),
              _ItemCommentsSection(itemId: item.id),
              SizedBox(height: AdminTheme.spaceLg),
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

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AdminTheme.spaceMd - 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AdminTheme.textOnLightSecondary,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AdminTheme.textOnLight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AssetImageSection extends StatelessWidget {
  const _AssetImageSection({required this.imageUrl});

  final String imageUrl;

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
            'Asset image',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textOnLightSecondary,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(height: AdminTheme.spaceMd),
          ClipRRect(
            borderRadius: BorderRadius.circular(AdminTheme.radiusMd),
            child: Image.network(
              imageUrl,
              fit: BoxFit.contain,
              width: double.infinity,
              height: 280,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return SizedBox(
                  width: double.infinity,
                  height: 280,
                  child: Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              (loadingProgress.expectedTotalBytes ?? 1)
                          : null,
                      color: AdminTheme.accent,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: double.infinity,
                  height: 200,
                  color: AdminTheme.textOnLightSecondary.withOpacity(0.08),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.broken_image_outlined, size: 48, color: AdminTheme.textOnLightSecondary.withOpacity(0.5)),
                      SizedBox(height: AdminTheme.spaceSm),
                      Text(
                        'Image failed to load',
                        style: TextStyle(fontSize: 13, color: AdminTheme.textOnLightSecondary),
                      ),
                      if (imageUrl.length < 120)
                        Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: SelectableText(
                            imageUrl,
                            style: TextStyle(fontSize: 11, color: AdminTheme.textOnLightSecondary.withOpacity(0.7)),
                            maxLines: 2,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemIssuesSection extends StatelessWidget {
  const _ItemIssuesSection({required this.itemId});

  final String itemId;

  static String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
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
          Text(
            'Issues',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textOnLightSecondary,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(height: AdminTheme.spaceMd),
          StreamBuilder<List<Issue>>(
            stream: ItemDetailsService.getIssuesStream(itemId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: AdminTheme.spaceMd),
                  child: Center(child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AdminTheme.accent),
                  )),
                );
              }
              final issues = snapshot.data ?? [];
              if (issues.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: AdminTheme.spaceSm),
                  child: Text(
                    'No issues reported.',
                    style: TextStyle(fontSize: 13, color: AdminTheme.textOnLightSecondary),
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: issues.map((issue) {
                  final isResolved = issue.status.toLowerCase() == 'resolved' || issue.status.toLowerCase() == 'closed';
                  return Container(
                    margin: EdgeInsets.only(bottom: AdminTheme.spaceSm),
                    padding: EdgeInsets.all(AdminTheme.spaceMd),
                    decoration: BoxDecoration(
                      color: AdminTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(AdminTheme.radiusMd),
                      border: Border.all(color: AdminTheme.textOnLightSecondary.withOpacity(0.15)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                issue.description,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AdminTheme.textOnLight,
                                  decoration: isResolved ? TextDecoration.lineThrough : null,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '${issue.priority} · ${issue.reporter.isNotEmpty ? issue.reporter : '—'} · ${_formatDate(issue.createdAt)}',
                                style: TextStyle(fontSize: 12, color: AdminTheme.textOnLightSecondary),
                              ),
                            ],
                          ),
                        ),
                        if (!isResolved)
                          TextButton(
                            onPressed: () async {
                              await ItemDetailsService.updateIssueStatus(itemId, issue.issueId, 'Resolved');
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Issue marked resolved')));
                              }
                            },
                            child: const Text('Resolve'),
                            style: TextButton.styleFrom(foregroundColor: AdminTheme.operationalGreen),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ItemHistorySection extends StatelessWidget {
  const _ItemHistorySection({required this.itemId});

  final String itemId;

  static String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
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
          Text(
            'History',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textOnLightSecondary,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(height: AdminTheme.spaceMd),
          StreamBuilder<List<HistoryEntry>>(
            stream: ItemDetailsService.getHistoryStream(itemId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: AdminTheme.spaceMd),
                  child: Center(child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AdminTheme.accent),
                  )),
                );
              }
              final entries = snapshot.data ?? [];
              if (entries.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: AdminTheme.spaceSm),
                  child: Text(
                    'No history yet.',
                    style: TextStyle(fontSize: 13, color: AdminTheme.textOnLightSecondary),
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: entries.map((e) => Padding(
                  padding: EdgeInsets.only(bottom: AdminTheme.spaceSm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatDate(e.timestamp),
                        style: TextStyle(fontSize: 12, color: AdminTheme.textOnLightSecondary),
                      ),
                      SizedBox(width: AdminTheme.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (e.title.isNotEmpty) Text(e.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AdminTheme.textOnLight)),
                            if (e.description.isNotEmpty) Text(e.description, style: TextStyle(fontSize: 13, color: AdminTheme.textOnLightSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                )).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ItemCommentsSection extends StatefulWidget {
  const _ItemCommentsSection({required this.itemId});

  final String itemId;

  @override
  State<_ItemCommentsSection> createState() => _ItemCommentsSectionState();
}

class _ItemCommentsSectionState extends State<_ItemCommentsSection> {
  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  static String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _addComment() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    final user = FirebaseService.currentUser?.email ?? 'Admin';
    await ItemDetailsService.addComment(widget.itemId, Comment(
      id: '',
      text: text,
      author: user,
      timestamp: DateTime.now(),
    ));
    _textController.clear();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Comment added')));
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
          Text(
            'Comments',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textOnLightSecondary,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(height: AdminTheme.spaceMd),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _textController,
                  decoration: InputDecoration(
                    hintText: 'Add a comment...',
                    hintStyle: TextStyle(color: AdminTheme.textOnLightSecondary.withOpacity(0.7)),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusSm)),
                    contentPadding: EdgeInsets.symmetric(horizontal: AdminTheme.spaceMd, vertical: 10),
                  ),
                  style: const TextStyle(fontSize: 14, color: AdminTheme.textOnLight),
                  maxLines: 1,
                  onSubmitted: (_) => _addComment(),
                ),
              ),
              SizedBox(width: AdminTheme.spaceSm),
              FilledButton(
                onPressed: _addComment,
                style: FilledButton.styleFrom(backgroundColor: AdminTheme.accent, foregroundColor: Colors.white),
                child: const Text('Post'),
              ),
            ],
          ),
          SizedBox(height: AdminTheme.spaceMd),
          StreamBuilder<List<Comment>>(
            stream: ItemDetailsService.getCommentsStream(widget.itemId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: AdminTheme.spaceMd),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AdminTheme.accent),
                    ),
                  ),
                );
              }
              final comments = snapshot.data ?? [];
              if (comments.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: AdminTheme.spaceSm),
                  child: Text(
                    'No comments yet.',
                    style: TextStyle(fontSize: 13, color: AdminTheme.textOnLightSecondary),
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: comments.map((c) => Padding(
                  padding: EdgeInsets.only(bottom: AdminTheme.spaceSm),
                  child: Container(
                    padding: EdgeInsets.all(AdminTheme.spaceSm),
                    decoration: BoxDecoration(
                      color: AdminTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(AdminTheme.radiusSm),
                      border: Border.all(color: AdminTheme.textOnLightSecondary.withOpacity(0.12)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.text, style: const TextStyle(fontSize: 14, color: AdminTheme.textOnLight)),
                        SizedBox(height: 4),
                        Text(
                          '${c.author} · ${_formatDate(c.timestamp)}',
                          style: TextStyle(fontSize: 11, color: AdminTheme.textOnLightSecondary),
                        ),
                      ],
                    ),
                  ),
                )).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
