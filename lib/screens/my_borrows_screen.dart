import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/borrow_model.dart';
import '../repositories/library_repository.dart';
import '../services/auth_service.dart';

class MyBorrowsScreen extends StatefulWidget {
  @override
  _MyBorrowsScreenState createState() => _MyBorrowsScreenState();
}

class _MyBorrowsScreenState extends State<MyBorrowsScreen> {
  final _repo = LibraryRepository();
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() async {
    _currentUserId = await AuthService.getUserId();
    setState(() {});
  }

  void _handleReturn(String borrowId) async {
    // Hiển thị Confirm dialog [cite: 200, 232]
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Xác nhận"),
        content: Text("Bạn muốn trả cuốn sách này?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Hủy")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text("Trả sách")),
        ],
      ),
    );

    if (confirm) {
      try {
        await _repo.returnBook(borrowId); 
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Đã trả sách thành công!")));
        setState(() {}); // Refresh danh sách [cite: 201]
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUserId == null) return Scaffold(body: Center(child: CircularProgressIndicator()));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Sách của tôi"),
          bottom: TabBar(
            tabs: [
              Tab(text: "Đang mượn"),
              Tab(text: "Đã trả"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildBorrowList(isReturned: false),
            _buildBorrowList(isReturned: true),
          ],
        ),
      ),
    );
  }

  Widget _buildBorrowList({required bool isReturned}) {
    return FutureBuilder<List<BorrowModel>>(
      future: _repo.getBorrowsByUser(_currentUserId!), 
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
        
        // Lọc theo trạng thái trả [cite: 202, 203]
        final list = snapshot.data!.where((b) => (b.status == 'returned') == isReturned).toList();

        if (list.isEmpty) return Center(child: Text("Không có dữ liệu"));

        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (context, index) {
            final borrow = list[index];
            final bool isOverdue = !isReturned && borrow.dueDate.isBefore(DateTime.now()); 

            return Card(
              color: isOverdue ? Colors.red.shade50 : null, // Highlight quá hạn [cite: 197]
              margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: ListTile(
                title: Text("Mã sách: ${borrow.bookId}"), 
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Ngày mượn: ${DateFormat('dd/MM/yyyy').format(borrow.borrowDate)}"), 
                    Text("Hạn trả: ${DateFormat('dd/MM/yyyy').format(borrow.dueDate)}"), 
                    if (isReturned) Text("Ngày trả: ${DateFormat('dd/MM/yyyy').format(borrow.returnDate!)}"), 
                    Text("Trạng thái: ${borrow.status}", style: TextStyle(fontWeight: FontWeight.bold)), 
                  ],
                ),
                trailing: !isReturned 
                  ? ElevatedButton(
                      onPressed: () => _handleReturn(borrow.borrowId), 
                      child: Text("Trả sách")
                    ) 
                  : Icon(Icons.check_circle, color: Colors.green),
              ),
            );
          },
        );
      },
    );
  }
}