import 'package:flutter/material.dart';
import 'services/firebase_service.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/books_list_screen.dart';

// HÀM MAIN PHẢI NẰM Ở NGOÀI CÙNG (TOP-LEVEL), KHÔNG ĐƯỢC NẰM TRONG CLASS
void main() async {
  // Đảm bảo Flutter được khởi tạo trước khi gọi Firebase
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Khởi tạo Firebase
    final firebaseService = FirebaseService();
    await firebaseService.initializeFirebase();
  } catch (e) {
    debugPrint("Lỗi khởi tạo Firebase: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản lý thư viện Firebase',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Màn hình khởi đầu
      home: LoginScreen(),
      // Các đường dẫn chuyển màn hình
      routes: {
        '/login': (context) => LoginScreen(),
        '/register': (context) => RegisterScreen(),
        '/books': (context) => const BooksListScreen(),
      },
    );
  }
}