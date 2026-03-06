Set<String> favoritePlaceIds = {};
class Place {
  final String id;
  final String name;
  final String imageUrl;
  final String description;
  final double rating;        // MỚI: Điểm đánh giá
  final List<String> gallery; // MỚI: Danh sách hình ảnh

  Place({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.description,
    required this.rating,
    required this.gallery,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      id: json['id'].toString(),
      name: json['name'] ?? 'Chưa cập nhật tên',
      imageUrl: json['imageUrl'] ?? 'https://via.placeholder.com/400x200?text=No+Image',
      description: json['description'] ?? 'Chưa có mô tả',
      // Parse an toàn cho rating
      rating: json['rating'] != null ? double.parse(json['rating'].toString()) : 5.0,
      // Ép kiểu mảng dynamic thành mảng String
      gallery: json['gallery'] != null ? List<String>.from(json['gallery']) : [],
    );
  }
}



