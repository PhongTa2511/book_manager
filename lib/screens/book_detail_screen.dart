import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/book_model.dart';
import '../models/borrow_model.dart';
import '../repositories/library_repository.dart';
import '../services/auth_service.dart';

class BookDetailScreen extends StatefulWidget {
  final BookModel book;
  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final LibraryRepository _repository = LibraryRepository();

  // Hàm hiển thị Dialog chọn ngày mượn
  void _showBorrowDialog() {
    int selectedDays = 7;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Mượn sách"),
        content: StatefulBuilder(
          builder: (context, setDialogState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Chọn số ngày mượn (1 - 30 ngày):"),
              Slider(
                value: selectedDays.toDouble(),
                min: 1, max: 30, divisions: 29,
                label: "$selectedDays ngày",
                onChanged: (val) => setDialogState(() => selectedDays = val.toInt()),
              ),
              Text("$selectedDays ngày", style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
          ElevatedButton(
            onPressed: () => _processBorrow(selectedDays),
            child: const Text("Xác nhận mượn"),
          ),
        ],
      ),
    );
  }

  // Hàm xử lý logic mượn sách
  void _processBorrow(int days) async {
    try {
      String? userId = await AuthService.getUserId();
      if (userId == null) throw Exception("Vui lòng đăng nhập lại");

      await _repository.borrowBook(userId, widget.book.bookId, days);

      if (!mounted) return; // Bảo vệ BuildContext (Async Gap)
      
      Navigator.pop(context); // Đóng dialog
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Mượn sách thành công!"), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi: ${e.toString()}"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Chi tiết sách")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thông tin chi tiết sách
            Text(widget.book.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Tác giả: ${widget.book.author}", style: const TextStyle(fontSize: 16)),
            Text("Thể loại: ${widget.book.category}"),
            Text("ISBN: ${widget.book.isbn}"),
            const SizedBox(height: 16),
            const Text("Mô tả:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(widget.book.description),
            const Divider(height: 32),

            // Nút mượn sách (Chỉ hiện nếu còn sách)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: widget.book.availableCopies > 0 ? _showBorrowDialog : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.book.availableCopies > 0 ? Colors.blue : Colors.grey,
                ),
                child: Text(widget.book.availableCopies > 0 ? "MƯỢN SÁCH" : "HẾT SÁCH"),
              ),
            ),

            const SizedBox(height: 24),
            const Text("Lịch sử mượn sách này:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            
            // StreamBuilder hiển thị lịch sử mượn của cuốn sách này
            FutureBuilder<List<BorrowModel>>(
              future: _repository.getBorrowsByBook(widget.book.bookId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const LinearProgressIndicator();
                if (snapshot.data!.isEmpty) return const Text("Chưa có lượt mượn nào.");

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final borrow = snapshot.data![index];
                    return ListTile(
                      leading: const Icon(Icons.history),
                      title: Text("Trạng thái: ${borrow.status}"),
                      subtitle: Text("Ngày mượn: ${DateFormat('dd/MM/yyyy').format(borrow.borrowDate)}"),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}