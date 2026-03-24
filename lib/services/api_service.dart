import 'dart:async';
import '../models/restaurant_model.dart';
import '../models/menu_model.dart';
import '../models/booking_model.dart';

abstract class ApiService {
  Future<List<RestaurantModel>> getRestaurants({String? query, List<String>? filters});
  Future<RestaurantModel> getRestaurantDetails(String id);
  Future<List<MenuModel>> getMenu(String restaurantId);
  Future<bool> createBooking(BookingModel booking);
}

class MockApiService implements ApiService {
  final List<RestaurantModel> _restaurants = [
    RestaurantModel(
      id: '1',
      name: 'Tàu Hoa Hoa - Hải Sản Tươi Sống',
      rating: 4.8,
      reviewCount: 342,
      address: 'Đường Nguyễn Dữ, Hải Cảng, TP. Quy Nhơn',
      distance: 1.5,
      priceRange: r'$$',
      category: ['Hải Sản', 'Bình Dân'],
      thumbnails: [
        'https://images.unsplash.com/photo-1544148103-0773bf10d330?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Hải sản tươi', 'Không gian rộng', 'Gió biển'],
      amenities: ['Wifi miễn phí', 'Chỗ đỗ xe ô tô rộng', 'Ghế trẻ em', 'Thanh toán thẻ', 'Máy lạnh'],
      description:
          'Nhà hàng hải sản nổi tiếng giữa lòng Quy Nhơn với nguồn hải sản tươi sống được đánh bắt hàng ngày bởi ngư dân địa phương. Không gian rộng thoáng, thích hợp cho gia đình và nhóm bạn.',
      openHours: '09:00 - 22:00',
      phone: '0256 3822 888',
      isPromoted: true,
      promoLabel: 'Giảm 15%',
    ),
    RestaurantModel(
      id: '2',
      name: 'Bánh Xèo Tôm Nhảy Gia Vỹ',
      rating: 4.6,
      reviewCount: 218,
      address: '14 Diên Hồng, Lê Hồng Phong, TP. Quy Nhơn',
      distance: 2.1,
      priceRange: r'$',
      category: ['Đặc Sản', 'Ăn Vặt'],
      thumbnails: [
        'https://images.unsplash.com/photo-1514933651103-005eec06c04b?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Đặc sản Bình Định', 'Bình dân', 'Menu đa dạng'],
      amenities: ['Chỗ đỗ xe máy', 'Ghế trẻ em', 'Mua mang về', 'Thanh toán mã QR'],
      description:
          'Thương hiệu bánh xèo tôm nhảy lâu đời nhất Quy Nhơn với hơn 20 năm phục vụ. Bánh giòn vàng ươm, tôm nhảy tươi rói, ăn kèm rau sống và nước mắm chua ngọt đặc trưng.',
      openHours: '10:00 - 21:00',
      phone: '0256 3811 234',
      isPromoted: false,
    ),
    RestaurantModel(
      id: '3',
      name: 'Surf Bar Quy Nhơn',
      rating: 4.9,
      reviewCount: 487,
      address: 'Bờ biển Xuân Diệu, TP. Quy Nhơn',
      distance: 0.8,
      priceRange: r'$$$',
      category: ['Bar/Pub', 'Lãng Mạn'],
      thumbnails: [
        'https://images.unsplash.com/photo-1536992266094-82847e1fd431?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1532634922-8fe0b757fb13?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Lãng mạn', 'Chill', 'Sát biển', 'Sunset view'],
      amenities: ['Wifi miễn phí', 'Quầy Bar', 'View biển', 'Được mang thú cưng', 'Âm nhạc sống'],
      description:
          'Quầy bar biển đẹp nhất Quy Nhơn nằm ngay sát mép nước. Thích hợp đến lúc hoàng hôn để thưởng thức cocktail và ngắm sunset tuyệt đẹp trên biển Quy Nhơn.',
      openHours: '15:00 - 23:30',
      phone: '0905 123 456',
      isPromoted: true,
      promoLabel: 'HOT',
    ),
    RestaurantModel(
      id: '4',
      name: 'Nhà Hàng Hướng Dương - Eo Gió',
      rating: 4.7,
      reviewCount: 156,
      address: 'Eo Gió, Nhơn Lý, TP. Quy Nhơn',
      distance: 20.5,
      priceRange: r'$$$',
      category: ['Hải Sản', 'Sang Trọng'],
      thumbnails: [
        'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1560611588-163f295eb145?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Cảnh đẹp', 'Eo Gió', 'Hải sản cao cấp'],
      amenities: ['Wifi miễn phí', 'Chỗ đỗ xe ô tô', 'Phòng VIP', 'Hỗ trợ xe điện', 'View núi biển'],
      description:
          'Nhà hàng sang trọng tại điểm du lịch Eo Gió nổi tiếng. Thực đơn hải sản cao cấp với view núi biển ngoạn mục. Lý tưởng cho các bữa tiệc gia đình và đối tác.',
      openHours: '08:00 - 22:00',
      phone: '0256 3847 567',
      isPromoted: false,
    ),
    RestaurantModel(
      id: '5',
      name: 'Cơm Niêu Bình Định',
      rating: 4.5,
      reviewCount: 293,
      address: '52 Trần Phú, Lê Lợi, TP. Quy Nhơn',
      distance: 1.2,
      priceRange: r'$',
      category: ['Cơm Việt', 'Gia Đình'],
      thumbnails: [
        'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Ẩm thực Bình Định', 'Cơm niêu', 'Gia đình'],
      amenities: ['Wifi miễn phí', 'Chỗ đỗ xe máy', 'Ghế trẻ em', 'Điều hòa'],
      description:
          'Nhà hàng cơm niêu chính hiệu Bình Định với công thức gia truyền 3 đời. Cơm niêu đất thơm dẻo, ăn kèm cá bống sốt tiêu đặc sản và canh chua đặc trưng xứ nẫu.',
      openHours: '10:30 - 21:30',
      phone: '0256 3899 111',
      isPromoted: false,
    ),
    RestaurantModel(
      id: '6',
      name: 'Nem Chợ Huyện & Bún Bò Quy Nhơn',
      rating: 4.4,
      reviewCount: 521,
      address: '78 Nguyễn Thái Học, TP. Quy Nhơn',
      distance: 0.6,
      priceRange: r'$',
      category: ['Bún/Phở', 'Ăn Sáng'],
      thumbnails: [
        'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1498654896293-37aacf113fd9?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Đặc sản nẫu', 'Bún bò', 'Nem chợ huyện'],
      amenities: ['Chỗ đỗ xe máy', 'Không gian thoáng', 'Mang về'],
      description:
          'Món bún bò Quy Nhơn nổi tiếng với nước dùng trong thanh ngọt khác hoàn toàn so với Huế và TP.HCM. Nem chợ Huyện - đặc sản không thể bỏ qua khi đến Bình Định.',
      openHours: '06:00 - 14:00',
      phone: '0905 678 901',
      isPromoted: true,
      promoLabel: 'Đặc biệt',
    ),
    RestaurantModel(
      id: '7',
      name: 'Sky Lounge FLC Quy Nhơn',
      rating: 4.8,
      reviewCount: 89,
      address: 'Khu nghỉ dưỡng FLC, Ghềnh Ráng, TP. Quy Nhơn',
      distance: 5.2,
      priceRange: r'$$$',
      category: ['Sang Trọng', 'Lãng Mạn'],
      thumbnails: [
        'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['5 sao', 'Sunset view', 'Fine dining'],
      amenities: ['Wifi miễn phí', 'Valet parking', 'Phòng VIP', 'Piano sống', 'Dress code'],
      description:
          'Nhà hàng fine dining tại tầng cao của resort 5 sao FLC Quy Nhơn. Thực đơn theo phong cách Âu-Á sáng tạo với nguyên liệu hải sản tươi ngon địa phương. Không gian lãng mạn tuyệt hảo cho kỷ niệm đặc biệt.',
      openHours: '18:00 - 23:00',
      phone: '0256 3888 999',
      isPromoted: true,
      promoLabel: '5★',
    ),
    RestaurantModel(
      id: '8',
      name: 'Quán Gỏi Cá Mai - Mực Nướng',
      rating: 4.6,
      reviewCount: 374,
      address: 'Khu du lịch Ghềnh Ráng, TP. Quy Nhơn',
      distance: 4.8,
      priceRange: r'$$',
      category: ['Hải Sản', 'Đặc Sản'],
      thumbnails: [
        'https://images.unsplash.com/photo-1579027989536-b7b1f875659b?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Gỏi cá mai', 'Mực nướng', 'View biển Ghềnh Ráng'],
      amenities: ['Wifi miễn phí', 'View biển', 'Chỗ đỗ xe', 'Không gian ngoài trời'],
      description:
          'Quán nổi tiếng với gỏi cá mai - đặc sản độc quyền của vùng biển Quy Nhơn. Cá mai ăn sống với rau thơm và mắm nêm đặc biệt. Cùng với mực một nắng nướng giòn tan.',
      openHours: '09:00 - 21:00',
      phone: '0905 234 567',
      isPromoted: false,
    ),
  ];

  final Map<String, List<MenuModel>> _menus = {
    '1': [
      MenuModel(
        categoryName: 'Hải Sản Tươi Sống',
        items: [
          MenuItem(name: 'Ghẹ hấp bia', description: 'Ghẹ sống hấp gừng bia thơm lừng, thịt chắc', price: 450000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Hàu nướng mỡ hành', description: 'Hàu sữa tươi nướng mỡ hành đậm đà', price: 90000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Tôm hùm hấp', description: 'Tôm hùm tươi hấp sả (300g/con)', price: 850000, imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
      MenuModel(
        categoryName: 'Món Ốc',
        items: [
          MenuItem(name: 'Ốc hương xào bơ tỏi', description: 'Ốc hương dai giòn với bơ tỏi thơm lừng', price: 250000, imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Ốc len xào dừa', description: 'Ốc len nhỏ xào với nước cốt dừa béo thơm', price: 180000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
      MenuModel(
        categoryName: 'Đồ Uống',
        items: [
          MenuItem(name: 'Bia Tiger lon', description: '', price: 25000, imageUrl: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Nước ngọt', description: '', price: 15000, imageUrl: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?auto=format&fit=crop&q=80&w=400'),
        ],
      )
    ],
    '2': [
      MenuModel(
        categoryName: 'Bánh Xèo',
        items: [
          MenuItem(name: 'Bánh xèo tôm nhảy', description: 'Đặc sản Bình Định mộc mạc mà siêu cuốn, ăn kèm rau sống tươi', price: 35000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Bánh xèo bò', description: 'Hương vị thịt bò mềm ngon phủ trên bánh xèo giòn rụm', price: 40000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Bánh xèo mực', description: 'Mực biển tươi giòn hòa quyện cùng bánh xèo đặc trưng', price: 45000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
      MenuModel(
        categoryName: 'Đặc Sản Bình Định',
        items: [
          MenuItem(name: 'Nem nướng Bình Định', description: 'Nem cuốn bánh tráng cùng bún, rau sống và nước chấm đặc biệt', price: 55000, imageUrl: 'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
      MenuModel(
        categoryName: 'Đồ Uống',
        items: [
          MenuItem(name: 'Sữa đậu nành tươi', description: 'Sữa đậu nành nguyên chất, làm mới mỗi buổi sáng', price: 15000, imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&q=80&w=400'),
        ],
      )
    ],
    '3': [
      MenuModel(
        categoryName: 'Cocktail & Mocktail',
        items: [
          MenuItem(name: 'Sunset Quy Nhon', description: 'Cocktail đặc trưng của Surf Bar với vị cam và chanh tươi', price: 155000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Pina Colada', description: 'Rượu rum, kem sâm, nước ép dứa tươi mát', price: 135000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Mojito Biển', description: 'Mint, chanh tươi, soda mát lạnh, thêm vị muối biển', price: 120000, imageUrl: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
      MenuModel(
        categoryName: 'Bia & Đồ Uống',
        items: [
          MenuItem(name: 'Bia Corona', description: 'Bia Corona dùng kèm chanh muối', price: 85000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
      MenuModel(
        categoryName: 'Đồ Nhắm',
        items: [
          MenuItem(name: 'Cá bò da nướng', description: 'Đặc sản của dân đi bar dọc bờ biển Quy Nhơn', price: 160000, imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Mực nướng sa tế', description: 'Mực ống nướng sa tế thơm cay đặc trưng', price: 180000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
        ],
      )
    ],
    '4': [
      MenuModel(
        categoryName: 'Món Khai Vị',
        items: [
          MenuItem(name: 'Nhum biển nướng phô mai', description: 'Nhum biển nướng ngậy mùi phô mai rắc mỡ cá', price: 120000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Gỏi cá mai Quy Nhơn', description: 'Gỏi cá mai ăn sống đặc sản Quy Nhơn', price: 150000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
      MenuModel(
        categoryName: 'Hải Sản Cao Cấp',
        items: [
          MenuItem(name: 'Cua hoàng đế hấp', description: 'Cua hoàng đế tươi nguyên con (bán theo kg)', price: 2400000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Tôm hùm Alaska nướng bơ', description: 'Tôm hùm Alaska nướng bơ tỏi, thịt ngọt chắc (450g)', price: 1800000, imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Bạch tuộc áp chảo', description: 'Bạch tuộc tươi áp chảo sốt đặc biệt', price: 350000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
      MenuModel(
        categoryName: 'Cơm & Mì',
        items: [
          MenuItem(name: 'Cơm chiên hải sản', description: 'Cơm chiên tơi hạt với đủ loại mực, tôm địa phương', price: 150000, imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&q=80&w=400'),
        ],
      )
    ],
    '5': [
      MenuModel(
        categoryName: 'Cơm Niêu',
        items: [
          MenuItem(name: 'Cơm niêu cá bống sốt tiêu', description: 'Cơm đất dẻo thơm, cá bống kho tiêu đặc sản Bình Định', price: 95000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Cơm niêu gà nướng', description: 'Cơm niêu đất ăn kèm gà ta nướng mắm', price: 120000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
      MenuModel(
        categoryName: 'Món Ăn Kèm',
        items: [
          MenuItem(name: 'Canh chua cá thu', description: 'Canh chua đặc trưng xứ nẫu với cá thu biển Quy Nhơn', price: 65000, imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Rau muống xào tỏi', description: 'Rau muống hái sáng, xào tỏi giòn thơm', price: 35000, imageUrl: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?auto=format&fit=crop&q=80&w=400'),
        ],
      )
    ],
    '6': [
      MenuModel(
        categoryName: 'Bún & Phở',
        items: [
          MenuItem(name: 'Bún bò Quy Nhơn', description: 'Nước dùng trong thanh ngọt, thịt bò mềm đặc trưng xứ nẫu', price: 45000, imageUrl: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Bún cá ngừ đại dương', description: 'Đặc sản độc quyền Bình Định với cá ngừ tươi đánh bắt', price: 50000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
      MenuModel(
        categoryName: 'Nem & Đặc Sản',
        items: [
          MenuItem(name: 'Nem chợ Huyện', description: 'Nem chua đặc sản Chợ Huyện, Bình Định - không có nơi nào sánh được (1 đĩa 5 cái)', price: 35000, imageUrl: 'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Bánh tráng nướng Phú Yên', description: 'Bánh tráng nướng giòn ăn kèm nem và rau sống', price: 25000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
        ],
      )
    ],
    '7': [
      MenuModel(
        categoryName: 'Fine Dining - Khai Vị',
        items: [
          MenuItem(name: 'Foie gras nướng sốt mận', description: 'Gan ngỗng nguyên con nướng áp chảo sốt mận đặc biệt', price: 450000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Sò điệp áp chảo bơ nghệ tây', description: 'Sò điệp biển Quy Nhơn áp chảo bơ Pháp, nghệ tây', price: 320000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
      MenuModel(
        categoryName: 'Fine Dining - Món Chính',
        items: [
          MenuItem(name: 'Bò Wagyu nướng tảng đá núi lửa', description: 'Thịt bò Wagyu A5 nướng tại bàn trên tảng đá basalt', price: 1200000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Cá mú hấp gừng kiểu Hong Kong', description: 'Cá mú 1kg hấp gừng hành, sốt tương đen đặc biệt', price: 680000, imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
    ],
    '8': [
      MenuModel(
        categoryName: 'Đặc Sản Biển Ghềnh Ráng',
        items: [
          MenuItem(name: 'Gỏi cá mai Ghềnh Ráng', description: 'Cá mai biển ăn sống với rau thơm rừng và mắm nêm cà pháo', price: 120000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Mực một nắng nướng', description: 'Mực ống phơi một nắng nướng trên than hoa giòn ngon', price: 220000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Cá ngừ đại dương nướng muối ớt', description: 'Cá ngừ đại dương tươi nướng muối ớt đặc biệt', price: 350000, imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
      MenuModel(
        categoryName: 'Đồ Uống',
        items: [
          MenuItem(name: 'Nước dừa tươi', description: 'Dừa xiêm tươi lạnh', price: 25000, imageUrl: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Bia Sài Gòn Đỏ', description: 'Lon 330ml', price: 20000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
        ],
      )
    ],
  };

  @override
  Future<List<RestaurantModel>> getRestaurants({String? query, List<String>? filters}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    List<RestaurantModel> result = _restaurants;

    if (query != null && query.isNotEmpty) {
      final q = query.toLowerCase();
      result = result.where((r) =>
        r.name.toLowerCase().contains(q) ||
        r.address.toLowerCase().contains(q) ||
        r.tags.any((tag) => tag.toLowerCase().contains(q)) ||
        r.category.any((c) => c.toLowerCase().contains(q))
      ).toList();
    }

    if (filters != null && filters.isNotEmpty) {
      result = result.where((r) =>
        filters.any((filter) =>
          r.category.contains(filter) ||
          r.tags.contains(filter) ||
          r.amenities.contains(filter) ||
          (filter == 'Ngoài trời' && (r.tags.contains('Gió biển') || r.amenities.contains('Không gian ngoài trời'))) ||
          (filter == 'Lãng Mạn' && r.category.contains('Lãng Mạn')) ||
          (filter == 'Bình Dân' && r.priceRange == r'\$') ||
          (filter == 'Sang Trọng' && r.priceRange == r'\$\$\$')
        )
      ).toList();
    }

    return result;
  }

  @override
  Future<RestaurantModel> getRestaurantDetails(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _restaurants.firstWhere(
      (r) => r.id == id,
      orElse: () => _restaurants.first,
    );
  }

  @override
  Future<List<MenuModel>> getMenu(String restaurantId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _menus[restaurantId] ?? _menus['1']!;
  }

  @override
  Future<bool> createBooking(BookingModel booking) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }
}
