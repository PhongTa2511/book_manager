import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book_model.dart';
import '../repositories/library_repository.dart';
import 'book_detail_screen.dart';

class BooksListScreen extends StatefulWidget {
  const BooksListScreen({super.key});

  @override
  State<BooksListScreen> createState() => _BooksListScreenState();
}

class _BooksListScreenState extends State<BooksListScreen> {
  final LibraryRepository _repository = LibraryRepository();
  String _searchKeyword = "";
  String _selectedCategory = "All";
  final List<String> _categories = ["All", "Novel", "Science", "History", "Technology"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Danh sách sách"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Thanh tìm kiếm và lọc danh mục
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: "Tìm kiếm theo tiêu đề, tác giả...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => _searchKeyword = value),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Thể loại"),
                  items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                  onChanged: (val) => setState(() => _selectedCategory = val!),
                ),
              ],
            ),
          ),
          
          // Danh sách sách Real-time
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('books').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return const Center(child: Text("Đã có lỗi xảy ra"));
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Chuyển đổi dữ liệu từ Firestore sang List<BookModel>
                var books = snapshot.data!.docs.map((doc) => 
                  BookModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();

                // Logic lọc dữ liệu tại local để mượt mà hơn
                if (_selectedCategory != "All") {
                  books = books.where((b) => b.category == _selectedCategory).toList();
                }
                if (_searchKeyword.isNotEmpty) {
                  books = books.where((b) => 
                    b.title.toLowerCase().contains(_searchKeyword.toLowerCase()) ||
                    b.author.toLowerCase().contains(_searchKeyword.toLowerCase())
                  ).toList();
                }

                if (books.isEmpty) return const Center(child: Text("Không tìm thấy sách nào"));

                return ListView.builder(
                  itemCount: books.length, // Đã sửa lỗi .size thành .length
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        title: Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("${book.author} | ${book.category}\nSẵn có: ${book.availableCopies}/${book.totalCopies}"),
                        isThreeLine: true,
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => Navigator.push(
                          context, 
                          MaterialPageRoute(builder: (context) => BookDetailScreen(book: book))
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}