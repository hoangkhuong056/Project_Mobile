class RestaurantModel {
  final String id;
  final String name;
  final double rating;
  final int reviewCount;
  final String address;
  final double distance;
  final String priceRange; // e.g. '$', '$$', '$$$'
  final List<String> category;
  final List<String> thumbnails;
  final List<String> tags;
  final List<String> amenities;
  final String description;
  final String openHours;
  final String phone;
  final bool isPromoted;
  final String? promoLabel; // e.g. "Giảm 20%"

  RestaurantModel({
    required this.id,
    required this.name,
    required this.rating,
    this.reviewCount = 0,
    required this.address,
    required this.distance,
    this.priceRange = '\$\$',
    required this.category,
    required this.thumbnails,
    required this.tags,
    required this.amenities,
    this.description = '',
    this.openHours = '08:00 - 22:00',
    this.phone = '',
    this.isPromoted = false,
    this.promoLabel,
  });

  String get coverImage => thumbnails.isNotEmpty ? thumbnails.first : '';

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviewCount: json['review_count'] ?? 0,
      address: json['address'] ?? '',
      distance: (json['distance'] ?? 0.0).toDouble(),
      priceRange: json['price_range'] ?? '\$\$',
      category: List<String>.from(json['category'] ?? []),
      thumbnails: List<String>.from(json['thumbnails'] ?? []),
      tags: List<String>.from(json['tags'] ?? []),
      amenities: List<String>.from(json['amenities'] ?? []),
      description: json['description'] ?? '',
      openHours: json['open_hours'] ?? '08:00 - 22:00',
      phone: json['phone'] ?? '',
      isPromoted: json['is_promoted'] ?? false,
      promoLabel: json['promo_label'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rating': rating,
      'review_count': reviewCount,
      'address': address,
      'distance': distance,
      'price_range': priceRange,
      'category': category,
      'thumbnails': thumbnails,
      'tags': tags,
      'amenities': amenities,
      'description': description,
      'open_hours': openHours,
      'phone': phone,
      'is_promoted': isPromoted,
      'promo_label': promoLabel,
    };
  }
}
