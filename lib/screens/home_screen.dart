import 'package:flutter/material.dart';
import '../models/place.dart';
import '../services/api_service.dart';
import '../widgets/place_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  List<Place> _places = [];
  bool _isLoading = true;
  String _errorMessage = '';

  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // MỚI: Khởi tạo danh sách các Bộ lọc
  String _selectedFilter = 'Tất cả';
  final List<String> _filters = [
    'Tất cả', 'Yêu thích', 'Việt Nam', 'Nhật Bản',
    'Indonesia', 'Pháp', 'Thụy Sĩ', 'Trung Quốc', 'UAE'
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final data = await _apiService.fetchPlaces();
      setState(() {
        _places = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  // Hàm loại bỏ dấu Tiếng Việt (Giữ nguyên từ phần trước)
  String _removeDiacritics(String text) {
    const vietnamese = 'aAeEoOuUiIdDyY';
    final vietnameseRegex = <RegExp>[
      RegExp(r'à|á|ạ|ả|ã|â|ầ|ấ|ậ|ẩ|ẫ|ă|ằ|ắ|ặ|ẳ|ẵ'), RegExp(r'À|Á|Ạ|Ả|Ã|Â|Ầ|Ấ|Ậ|Ẩ|Ẫ|Ă|Ằ|Ắ|Ặ|Ẳ|Ẵ'),
      RegExp(r'è|é|ẹ|ẻ|ẽ|ê|ề|ế|ệ|ể|ễ'), RegExp(r'È|É|Ẹ|Ẻ|Ẽ|Ê|Ề|Ế|Ệ|Ể|Ễ'),
      RegExp(r'ò|ó|ọ|ỏ|õ|ô|ồ|ố|ộ|ổ|ỗ|ơ|ờ|ớ|ợ|ở|ỡ'), RegExp(r'Ò|Ó|Ọ|Ỏ|Õ|Ô|Ồ|Ố|Ộ|Ổ|Ỗ|Ơ|Ờ|Ớ|Ợ|Ở|Ỡ'),
      RegExp(r'ù|ú|ụ|ủ|ũ|ư|ừ|ứ|ự|ử|ữ'), RegExp(r'Ù|Ú|Ụ|Ủ|Ũ|Ư|Ừ|Ứ|Ự|Ử|Ữ'),
      RegExp(r'ì|í|ị|ỉ|ĩ'), RegExp(r'Ì|Í|Ị|Ỉ|Ĩ'),
      RegExp(r'đ'), RegExp(r'Đ'),
      RegExp(r'ỳ|ý|ỵ|ỷ|ỹ'), RegExp(r'Ỳ|Ý|Ỵ|Ỷ|Ỹ')
    ];
    var result = text;
    for (var i = 0; i < vietnamese.length; ++i) {
      result = result.replaceAll(vietnameseRegex[i], vietnamese[i]);
    }
    return result;
  }

  // MỚI: Lọc kết hợp Cả Nút Filter + Thanh Search
  List<Place> get _filteredPlaces {
    List<Place> result = _places;

    // 1. Lọc theo danh mục (Quốc gia hoặc Yêu thích)
    if (_selectedFilter == 'Yêu thích') {
      result = result.where((p) => favoritePlaceIds.contains(p.id)).toList();
    } else if (_selectedFilter != 'Tất cả') {
      // Vì data Mock có dạng "Cố đô Kyoto, Nhật Bản", nên ta check xem tên có chứa quốc gia không
      result = result.where((p) => p.name.contains(_selectedFilter)).toList();
    }

    // 2. Lọc tiếp bằng chữ (Thanh tìm kiếm)
    if (_searchQuery.trim().isNotEmpty) {
      final queryNoMark = _removeDiacritics(_searchQuery).toLowerCase().trim();
      result = result.where((place) {
        final nameNoMark = _removeDiacritics(place.name).toLowerCase();
        return nameNoMark.contains(queryNoMark);
      }).toList();
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('TH3 - Nguyễn Thái Anh - 2351160502', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterChips(), // MỚI: Gọi thanh Filter hiển thị ở đây
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      color: Colors.teal,
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: 'Tìm kiếm điểm đến...',
          hintStyle: TextStyle(color: Colors.grey[500]),
          prefixIcon: const Icon(Icons.search, color: Colors.teal),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.cancel, color: Colors.grey),
            onPressed: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
              FocusScope.of(context).unfocus();
            },
          ) : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  // MỚI: Giao diện thanh Lọc Nổi
  Widget _buildFilterChips() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.teal,
        // Tạo bo viền lõm xuống nhìn rất mượt
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;
          final isFavBtn = filter == 'Yêu thích';

          return Padding(
            padding: const EdgeInsets.only(right: 8.0, bottom: 12),
            child: ChoiceChip(
              label: Row(
                children: [
                  if (isFavBtn) ...[
                    Icon(Icons.favorite, size: 16, color: isSelected ? Colors.white : Colors.redAccent),
                    const SizedBox(width: 4),
                  ],
                  Text(filter, style: TextStyle(
                    color: isSelected ? Colors.teal : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  )),
                ],
              ),
              selected: isSelected,
              selectedColor: Colors.white, // Màu nút khi được chọn
              backgroundColor: Colors.teal[300], // Màu nút bình thường
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide.none),
              onSelected: (selected) {
                setState(() => _selectedFilter = filter);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.teal));
    }
    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 80, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(_errorMessage),
            ElevatedButton(onPressed: _loadData, child: const Text('Thử lại'))
          ],
        ),
      );
    }
    if (_filteredPlaces.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_selectedFilter == 'Yêu thích' ? Icons.favorite_border : Icons.search_off_rounded, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(_selectedFilter == 'Yêu thích' ? 'Chưa có địa điểm yêu thích nào' : 'Không tìm thấy kết quả', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      itemCount: _filteredPlaces.length,
      itemBuilder: (context, index) {
        // MỚI: Truyền callback để Cập nhật lại list khi từ màn chi tiết trở về
        return PlaceCard(
          place: _filteredPlaces[index],
          onUpdate: () => setState(() {}),
        );
      },
    );
  }
}