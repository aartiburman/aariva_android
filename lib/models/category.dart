class CategoryModel {
  final String id;
  final String name;
  final String? icon;
  final String? image;

  CategoryModel({
    required this.id,
    required this.name,
    this.icon,
    this.image,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? json['category_name'] as String? ?? json['category'] as String? ?? '',
      icon: json['icon'] is String ? json['icon'] as String : null,
      image: json['image'] is String ? json['image'] as String : (json['category_image'] is String ? json['category_image'] as String : (json['category_icon'] is String ? json['category_icon'] as String : null)),
    );
  }
}
