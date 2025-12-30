import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _userIdKey = 'current_user_id';
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. Đăng ký tài khoản (Firebase Auth + Firestore)
  static Future<void> signUp(UserModel user, String password) async {
    try {
      // Tạo tài khoản trên Firebase Auth
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: user.email.trim(),
        password: password.trim(),
      );

      // Lấy UID từ Firebase Auth để làm Document ID trong Firestore
      String uid = result.user!.uid;

      // Lưu thông tin chi tiết vào Firestore collection 'users'
      await _db.collection('users').doc(uid).set({
        ...user.toMap(),
        'userId': uid, // Ghi đè userId bằng UID của Firebase Auth
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Lưu session vào máy
      await saveUserId(uid);
    } on FirebaseAuthException catch (e) {
      throw Exception(_getAuthErrorMessage(e.code));
    } catch (e) {
      throw Exception("Lỗi đăng ký: $e");
    }
  }

  // 2. Đăng nhập tài khoản
  static Future<void> login(String email, String password) async {
    try {
      // Xác thực với Firebase Auth
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // Lưu ID người dùng vào SharedPreferences sau khi đăng nhập thành công
      await saveUserId(result.user!.uid);
    } on FirebaseAuthException catch (e) {
      throw Exception(_getAuthErrorMessage(e.code));
    } catch (e) {
      throw Exception("Lỗi đăng nhập: $e");
    }
  }

  // --- Các hàm hỗ trợ Session ---

  static Future<void> saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, userId);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  static Future<void> logout() async {
    await _auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
  }

  // Chuyển đổi mã lỗi Firebase sang tiếng Việt dễ hiểu
  static String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use': return "Email này đã được sử dụng.";
      case 'invalid-email': return "Định dạng email không hợp lệ.";
      case 'user-not-found': return "Không tìm thấy người dùng này.";
      case 'wrong-password': return "Mật khẩu không chính xác.";
      case 'weak-password': return "Mật khẩu quá yếu (tối thiểu 6 ký tự).";
      default: return "Lỗi xác thực: $code";
    }
  }
}