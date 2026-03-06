import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/place.dart';
import '../screens/detail_screen.dart';

class PlaceCard extends StatelessWidget {
  final Place place;
  final VoidCallback onUpdate; // MỚI: Gọi lệnh cập nhật màn hình chính

  const PlaceCard({super.key, required this.place, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    // Kiểm tra xem ID của thẻ này có nằm trong danh sách yêu thích không
    bool isFav = favoritePlaceIds.contains(place.id);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          // MỚI: Dùng await để app chờ người dùng xem xong chi tiết rồi mới chạy hàm onUpdate()
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DetailScreen(place: place)),
          );
          onUpdate();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'image_${place.id}',
                  child: CachedNetworkImage(
                    imageUrl: place.imageUrl, height: 200, width: double.infinity, fit: BoxFit.cover,
                    placeholder: (context, url) => Container(height: 200, color: Colors.grey[200], child: const Center(child: CircularProgressIndicator(color: Colors.teal))),
                  ),
                ),
                // MỚI: Hiển thị trái tim nổi đè lên ảnh thẻ Card
                if (isFav)
                  Positioned(
                    top: 12, right: 12,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 18,
                      child: const Icon(Icons.favorite, color: Colors.redAccent, size: 20),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(place.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          const SizedBox(width: 4),
                          Text(place.rating.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(place.description, style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}