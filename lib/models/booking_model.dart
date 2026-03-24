class BookingModel {
  final String? id;           // UUID từ Supabase
  final String restaurantId;
  final String? userId;
  final String date;
  final String timeSlot;
  final String tableType;
  final int guestCount;
  final String note;
  final String status;        // 'pending', 'confirmed', 'cancelled'
  final String? restaurantName;   // join từ restaurants
  final String? restaurantImage;  // join từ restaurants
  final String? restaurantAddress;
  final String? createdAt;

  BookingModel({
    this.id,
    required this.restaurantId,
    this.userId,
    required this.date,
    required this.timeSlot,
    required this.tableType,
    required this.guestCount,
    required this.note,
    this.status = 'pending',
    this.restaurantName,
    this.restaurantImage,
    this.restaurantAddress,
    this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    // Hỗ trợ join từ Supabase: restaurants(name, thumbnails, address)
    final restaurant = json['restaurants'] as Map<String, dynamic>?;
    final thumbnails = restaurant?['thumbnails'];
    String? imageUrl;
    if (thumbnails is List && thumbnails.isNotEmpty) {
      imageUrl = thumbnails.first?.toString();
    } else if (thumbnails is String) {
      imageUrl = thumbnails;
    }

    return BookingModel(
      id: json['id']?.toString(),
      restaurantId: json['restaurant_id'] ?? '',
      userId: json['user_id']?.toString(),
      date: json['date'] ?? '',
      timeSlot: json['time_slot'] ?? '',
      tableType: json['table_type'] ?? '',
      guestCount: json['guest_count'] ?? 1,
      note: json['note'] ?? '',
      status: json['status'] ?? 'pending',
      restaurantName: restaurant?['name']?.toString(),
      restaurantImage: imageUrl,
      restaurantAddress: restaurant?['address']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'restaurant_id': restaurantId,
      if (userId != null) 'user_id': userId,
      'date': date,
      'time_slot': timeSlot,
      'table_type': tableType,
      'guest_count': guestCount,
      'note': note,
      'status': status,
    };
  }

  /// Label hiển thị trạng thái
  String get statusLabel {
    switch (status) {
      case 'confirmed': return 'Đã xác nhận';
      case 'cancelled': return 'Đã hủy';
      case 'completed': return 'Hoàn thành';
      default: return 'Chờ xác nhận';
    }
  }
}
