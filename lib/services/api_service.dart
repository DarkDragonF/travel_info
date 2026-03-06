import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/place.dart';

class ApiService {
  static const String apiUrl = 'https://69aaa2a4e051e9456fa1fbd7.mockapi.io/destinations';

  Future<List<Place>> fetchPlaces() async {
    try {
      final response = await http.get(Uri.parse(apiUrl)).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);

        return jsonList.map((json) => Place.fromJson(json)).toList();
      } else {
        throw Exception('Lỗi Server: Mã ${response.statusCode}');
      }
    } catch (e) {
      print('LỖI GỐC LÀ: $e'); // In lỗi ra console để dễ theo dõi
      throw Exception('Không thể kết nối mạng. Vui lòng kiểm tra Wifi/4G và thử lại!');
    }
  }
}



