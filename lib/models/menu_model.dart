class MenuItem {
  final String? id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;

  MenuItem({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      imageUrl: json['image_url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'price': price,
      'image_url': imageUrl,
    };
  }
}

class MenuModel {
  final String categoryName;
  final List<MenuItem> items;

  MenuModel({
    required this.categoryName,
    required this.items,
  });

  factory MenuModel.fromJson(Map<String, dynamic> json) {
    return MenuModel(
      categoryName: json['category_name'] ?? '',
      items: (json['items'] as List?)?.map((i) => MenuItem.fromJson(i)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_name': categoryName,
      'items': items.map((i) => i.toJson()).toList(),
    };
  }
}
