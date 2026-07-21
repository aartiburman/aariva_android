import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../services/content_service.dart';
import '../../utils/helpers.dart';
import 'blog_detail_screen.dart';

class BlogScreen extends StatefulWidget {
  const BlogScreen({super.key});

  @override
  State<BlogScreen> createState() => _BlogScreenState();
}

class _BlogScreenState extends State<BlogScreen> {
  final ContentService _contentService = ContentService();

  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _blogs = [];

  @override
  void initState() {
    super.initState();
    _fetchBlogs();
  }

  Future<void> _fetchBlogs() async {
    setState(() => _isLoading = true);
    try {
      final blogs = await _contentService.getBlogs();
      if (mounted) setState(() {
        _blogs = blogs;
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
      appBar: AppBar(title: const Text('Blog')),
      body: _isLoading
          ? _buildSkeleton(colorScheme)
          : _error != null
              ? _buildError(theme, colorScheme)
              : _blogs.isEmpty
                  ? _buildEmpty(theme, colorScheme)
                  : RefreshIndicator(
                      onRefresh: _fetchBlogs,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _blogs.length + 1,
                        itemBuilder: (context, index) {
                          if (index == _blogs.length) return const SizedBox(height: 16);
                          return _buildBlogCard(_blogs[index], theme, colorScheme);
                        },
                        itemExtent: null,
                      ),
                    ),
    );
  }

  Widget _buildSkeleton(ColorScheme colorScheme) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: _BlogCardSkeleton(colorScheme: colorScheme),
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
            Text('Failed to load blogs', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: _fetchBlogs, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.article_outlined, size: 64, color: colorScheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text('No blogs yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Check back later for updates', style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _buildBlogCard(Map<String, dynamic> blog, ThemeData theme, ColorScheme colorScheme) {
    final title = _getString(blog, ['title', 'name', 'blog_title', 'heading', 'post_title']);
    final description = _getString(blog, ['description', 'content', 'short_description', 'excerpt', 'summary', 'body']);
    final imageUrl = _getImage(blog);
    final slug = _getString(blog, ['slug', 'url_slug', 'id', 'blog_slug', 'post_slug']);
    final date = _parseDate(blog);
    final dateStr = date != null ? timeAgo(date) : '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: slug.isNotEmpty
              ? () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => BlogDetailScreen(slug: slug),
                ))
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (imageUrl.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: imageUrl,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => _buildImagePlaceholder(colorScheme),
                  errorWidget: (_, _, _) => _buildImagePlaceholder(colorScheme),
                )
              else
                _buildImagePlaceholder(colorScheme),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (dateStr.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 14, color: colorScheme.onSurfaceVariant),
                          const SizedBox(width: 4),
                          Text(dateStr, style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder(ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2C2C2C), Color(0xFF1A1A1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(Icons.image_outlined, size: 48, color: colorScheme.onSurface),
      ),
    );
  }
}

class _BlogCardSkeleton extends StatelessWidget {
  final ColorScheme colorScheme;

  const _BlogCardSkeleton({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final base = colorScheme.surfaceContainerHighest;
    final highlight = colorScheme.brightness == Brightness.dark
        ? base.withAlpha(180)
        : Colors.white;

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 180, width: double.infinity, color: Colors.white),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 14, width: double.infinity, color: Colors.white),
                  const SizedBox(height: 8),
                  Container(height: 14, width: 200, color: Colors.white),
                  const SizedBox(height: 12),
                  Container(height: 12, width: 60, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
