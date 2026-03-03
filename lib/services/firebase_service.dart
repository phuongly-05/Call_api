import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/food.dart';

class FirebaseService {
  // Định nghĩa URL chính xác cho Database ở khu vực Singapore
  final String _dbUrl =
      'https://call-api-30044-default-rtdb.asia-southeast1.firebasedatabase.app/';

  // Khởi tạo reference sử dụng instanceFor để chỉ định URL và Region
  DatabaseReference get _foodsRef {
    return FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: _dbUrl,
    ).ref('foods');
  }

  Future<List<Food>> fetchFoods() async {
    try {
      // Sử dụng get() để lấy dữ liệu một lần
      final snapshot = await _foodsRef.get();

      if (!snapshot.exists) {
        return [];
      }

      final value = snapshot.value;
      if (value is Map) {
        final List<Food> list = [];
        value.forEach((key, dynamic item) {
          if (item is Map) {
            // Chuyển đổi dữ liệu từ Map sang Model Food
            list.add(
              Food.fromJson(Map<String, dynamic>.from(item), key.toString()),
            );
          }
        });
        return list;
      }

      return [];
    } catch (e) {
      // In lỗi ra console để bạn dễ theo dõi nếu có vấn đề mạng
      print('Lỗi FirebaseService: $e');
      throw Exception('Lỗi khi tải dữ liệu: $e');
    }
  }
}
