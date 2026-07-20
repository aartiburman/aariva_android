import 'package:flutter/material.dart';

class BannerCarousel extends StatefulWidget {
  final List<Map<String, dynamic>> banners;
  final double height;
  final VoidCallback? onTap;

  const BannerCarousel({
    super.key,
    required this.banners,
    this.height = 150,
    this.onTap,
  });

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  late final PageController _controller;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.88);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _bannerImage(Map<String, dynamic> banner) {
    final raw = banner['image'];
    if (raw is List && raw.isNotEmpty && raw.first is String) return raw.first as String;
    if (raw is String && raw.isNotEmpty) return raw;
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final goldGradient = [
      colorScheme.primary,
      colorScheme.tertiary,
    ];

    return Column(
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _controller,
            padEnds: false,
            itemCount: widget.banners.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (context, index) {
              final banner = widget.banners[index];
              final imageUrl = _bannerImage(banner);
              return GestureDetector(
                onTap: widget.onTap,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    image: imageUrl.isNotEmpty
                        ? DecorationImage(image: NetworkImage(imageUrl), fit: BoxFit.cover)
                        : null,
                    gradient: imageUrl.isEmpty
                        ? LinearGradient(colors: goldGradient, begin: Alignment.topLeft, end: Alignment.bottomRight)
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.shadow.withAlpha(30),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        banner['title'] is String ? banner['title'] as String : 'Special Offer',
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 6, color: Colors.black54)]),
                      ),
                      if (banner['description'] is String && (banner['description'] as String).isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          banner['description'] as String,
                          style: const TextStyle(color: Colors.white, fontSize: 14, shadows: [Shadow(blurRadius: 6, color: Colors.black54)]),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (widget.banners.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.banners.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == _current ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: i == _current ? colorScheme.primary : colorScheme.outline.withAlpha(120),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
