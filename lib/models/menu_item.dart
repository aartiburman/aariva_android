class MenuItem {
  final String id;
  final String title;
  final String? url;
  final String? icon;
  final List<MenuItem> children;

  MenuItem({
    required this.id,
    required this.title,
    this.url,
    this.icon,
    this.children = const [],
  });

  static String? _str(dynamic v) => v is String ? v : null;

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id']?.toString() ?? '',
      title: _str(json['title']) ?? _str(json['name']) ?? _str(json['label']) ?? '',
      url: _str(json['url']) ?? _str(json['link']),
      icon: _str(json['icon']),
      children: (json['children'] as List<dynamic>?)
              ?.map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
