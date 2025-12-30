import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../repositories/library_repository.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = LibraryRepository();
  
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  String _selectedRole = 'student';

  void _register() async {
    if (_formKey.currentState!.validate()) {
      try {
        // Tạo ID ngẫu nhiên cho user
        String userId = FirebaseFirestore.instance.collection('users').doc().id;
        
        UserModel newUser = UserModel(
          userId: userId,
          email: _emailController.text,
          fullName: _nameController.text,
          phoneNumber: _phoneController.text,
          address: _addressController.text,
          createdAt: DateTime.now(),
          role: _selectedRole,
        );

        await _repo.addUser(newUser);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Đăng ký thành công!")));
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen()));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Đăng ký tài khoản")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(labelText: "Email"),
              validator: (v) => !v!.contains('@') ? "Email không hợp lệ" : null,
            ),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(labelText: "Họ và tên"),
              validator: (v) => v!.isEmpty ? "Không được để trống" : null,
            ),
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(labelText: "Số điện thoại"),
              validator: (v) => v!.length < 10 ? "SĐT không hợp lệ" : null,
            ),
            TextFormField(
              controller: _addressController,
              decoration: InputDecoration(labelText: "Địa chỉ"),
            ),
            DropdownButtonFormField(
              value: _selectedRole,
              items: ['student', 'teacher', 'admin'].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
              onChanged: (val) => setState(() => _selectedRole = val as String),
              decoration: InputDecoration(labelText: "Vai trò"),
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: _register, child: Text("Đăng ký")),
          ],
        ),
      ),
    );
  }
}