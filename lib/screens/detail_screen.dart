import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:webview_flutter/webview_flutter.dart'; // MỚI: Thư viện nhúng bản đồ
import '../models/place.dart';

class DetailScreen extends StatefulWidget {
  final Place place;
  const DetailScreen({super.key, required this.place});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final WebViewController _mapController; // Biến điều khiển Bản đồ

  @override
  @override
  void initState() {
    super.initState();

    // 1. Mã hóa tên địa điểm để đưa vào đường link
    final String encodedName = Uri.encodeComponent(widget.place.name);

    // 2. MỚI: Tự tạo một trang HTML ảo có chứa thẻ <iframe> của Google Maps
    final String htmlContent = '''
      <!DOCTYPE html>
      <html>
        <head>
          <meta name="viewport" content="width=device-width, initial-scale=1.0">
          <style>
            body { margin: 0; padding: 0; }
            /* Cấu hình iframe tràn viền 100% để lấp đầy khung WebView */
            iframe { width: 100vw; height: 100vh; border: none; }
          </style>
        </head>
        <body>
          <iframe 
            src="https://maps.google.com/maps?q=$encodedName&t=&z=14&ie=UTF8&iwloc=&output=embed" 
            frameborder="0" 
            scrolling="no" 
            marginheight="0" 
            marginwidth="0">
          </iframe>
        </body>
      </html>
    ''';

    // 3. Khởi tạo WebView và nạp đoạn HTML ảo vừa tạo vào
    _mapController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadHtmlString(htmlContent); // Dùng loadHtmlString thay vì loadRequest
  }
  void _toggleFavorite() {
    setState(() {
      if (favoritePlaceIds.contains(widget.place.id)) {
        favoritePlaceIds.remove(widget.place.id);
      } else {
        favoritePlaceIds.add(widget.place.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isFavorite = favoritePlaceIds.contains(widget.place.id);

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: Colors.teal,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'image_${widget.place.id}',
                child: CachedNetworkImage(imageUrl: widget.place.imageUrl, fit: BoxFit.cover),
              ),
            ),
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black45,
                child: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.redAccent : Colors.grey,
                    ),
                    onPressed: _toggleFavorite,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(widget.place.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.orange, size: 20),
                            const SizedBox(width: 4),
                            Text(widget.place.rating.toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 16)),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ==========================================
                  // MỚI: KHU VỰC HIỂN THỊ BẢN ĐỒ GOOGLE MAPS
                  // ==========================================
                  const Text('Bản đồ khu vực', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    height: 250, // Chiều cao của khung bản đồ
                    width: double.infinity,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300, width: 1.5),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                        ]
                    ),
                    clipBehavior: Clip.hardEdge, // Bo góc cho bản đồ
                    // Nhúng WebView vào đây
                    child: WebViewWidget(controller: _mapController),
                  ),
                  // ==========================================

                  const SizedBox(height: 32),
                  const Text('Giới thiệu', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text(widget.place.description, style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black54)),
                  const SizedBox(height: 32),

                  if (widget.place.gallery.isNotEmpty) ...[
                    const Text('Bộ sưu tập ảnh', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 140,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.place.gallery.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.only(right: 16),
                            width: 200,
                            clipBehavior: Clip.hardEdge,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))]
                            ),
                            child: CachedNetworkImage(
                              imageUrl: widget.place.gallery[index], fit: BoxFit.cover,
                              placeholder: (context, url) => Container(color: Colors.grey[200]),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
          )
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}