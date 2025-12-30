import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';

class FirebaseService {
  // Phương thức khởi tạo Firebase cho toàn bộ ứng dụng
  Future<void> initializeFirebase() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      print("Kết nối Firebase thành công!");
    } catch (e) {
      print("Lỗi khi kết nối Firebase: $e");
      rethrow; // Ném lỗi để main.dart có thể xử lý nếu cần
    }
  }
}