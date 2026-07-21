import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../services/content_service.dart';
import '../../utils/helpers.dart';

class BlogDetailScreen extends StatefulWidget {
  final String slug;

  const BlogDetailScreen({super.key, required this.slug});

  @override
  State<BlogDetailScreen> createState() => _BlogDetailScreenState();
}

class _BlogDetailScreenState extends State<BlogDetailScreen> {
  final ContentService _contentService = ContentService();

  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _blog;

  @override
  void initState() {
    super.initState();
    _fetchBlogDetail();
  }

  Future<void> _fetchBlogDetail() async {
    setState(() => _isLoading = true);
    try {
      final blog = await _contentService.getBlogDetail(widget.slug);
      if (mounted) setState(() {
        _blog = blog;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  String _getString(Map<String, dynamic> map, List<String> keys, [String fallback = '']) {
    for (final key in keys) {
      final val = map[key];
      if (val is String && val.isNotEmpty) return val;
    }
    return fallback;
  }

  String _getImage(Map<String, dynamic> map) {
    for (final key in ['image', 'featured_image', 'thumbnail', 'blog_image', 'cover']) {
      final val = map[key];
      if (val is String && val.isNotEmpty) return val;
    }
    return '';
  }

  DateTime? _parseDate(Map<String, dynamic> map) {
    for (final key in ['date', 'created_at', 'published_at', 'updated_at', 'createdAt', 'publishDate']) {
      final val = map[key];
      if (val is String) {
        final dt = DateTime.tryParse(val);
        if (dt != null) return dt;
      }
      if (val is DateTime) return val;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_blog != null ? _getString(_blog!, ['title', 'name', 'blog_title', 'heading']) : 'Blog')),
      body: _isLoading
          ? _buildSkeleton(colorScheme)
          : _error != null
              ? _buildError(theme, colorScheme)
              : _buildContent(theme, colorScheme),
    );
  }

  Widget _buildSkeleton(ColorScheme colorScheme) {
    final base = colorScheme.surfaceContainerHighest;
    final highlight = colorScheme.brightness == Brightness.dark
        ? base.withAlpha(180)
        : Colors.white;

    return SingleChildScrollView(
      child: Shimmer.fromColors(
        baseColor: base,
        highlightColor: highlight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 200, width: double.infinity, color: Colors.white),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 20, width: double.infinity, color: Colors.white),
                  const SizedBox(height: 8),
                  Container(height: 20, width: 250, color: Colors.white),
                  const SizedBox(height: 16),
                  Container(height: 14, width: 100, color: Colors.white),
                  const SizedBox(height: 24),
                  for (int i = 0; i < 8; i++) ...[
                    Container(height: 14, width: double.infinity, color: Colors.white),
                    const SizedBox(height: 8),
                  ],
                  Container(height: 14, width: 150, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text('Failed to load blog', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: _fetchBlogDetail, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(ThemeData theme, ColorScheme colorScheme) {
    final blog = _blog!;
    final title = _getString(blog, ['title', 'name', 'blog_title', 'heading', 'post_title']);
    final imageUrl = _getImage(blog);
    final date = _parseDate(blog);
    final content = _getString(blog, ['content', 'description', 'body', 'full_content', 'blog_content', 'detail']);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl.isNotEmpty)
            CachedNetworkImage(
              imageUrl: imageUrl,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
              placeholder: (_, _) => Container(
                height: 200,
                color: colorScheme.surfaceContainerHighest,
                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              errorWidget: (_, _, _) => Container(
                height: 200,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF2C2C2C), Color(0xFF1A1A1A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(child: Icon(Icons.image_outlined, size: 48, color: colorScheme.onSurface)),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                if (date != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 16, color: colorScheme.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Text(formatDate(date), style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ],
                if (content.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 16),
                  Text(content, style: theme.textTheme.bodyLarge?.copyWith(height: 1.7)),
                ],
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
