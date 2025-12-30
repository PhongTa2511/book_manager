import 'package:cloud_firestore/cloud_firestore.dart';

class BorrowModel {
  final String borrowId;
  final String userId;
  final String bookId;
  final DateTime borrowDate;
  final DateTime dueDate;
  final DateTime? returnDate;
  final String status;
  final String? notes;

  BorrowModel({
    required this.borrowId,
    required this.userId,
    required this.bookId,
    required this.borrowDate,
    required this.dueDate,
    this.returnDate,
    required this.status,
    this.notes,
  });

  factory BorrowModel.fromMap(Map<String, dynamic> map, String id) {
    return BorrowModel(
      borrowId: id,
      userId: map['userId'] ?? '',
      bookId: map['bookId'] ?? '',
      borrowDate: (map['borrowDate'] as Timestamp).toDate(),
      dueDate: (map['dueDate'] as Timestamp).toDate(),
      returnDate: map['returnDate'] != null 
          ? (map['returnDate'] as Timestamp).toDate() 
          : null,
      status: map['status'] ?? 'borrowed',
      notes: map['notes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'bookId': bookId,
      'borrowDate': Timestamp.fromDate(borrowDate),
      'dueDate': Timestamp.fromDate(dueDate),
      'returnDate': returnDate != null ? Timestamp.fromDate(returnDate!) : null,
      'status': status,
      'notes': notes,
    };
  }
}