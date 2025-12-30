import 'package:cloud_firestore/cloud_firestore.dart';

class BookModel {
  final String bookId;
  final String title;
  final String author;
  final String isbn;
  final String category;
  final String description;
  final int totalCopies;
  final int availableCopies;
  final int publishedYear;
  final String publisher;
  final DateTime createdAt;

  BookModel({
    required this.bookId,
    required this.title,
    required this.author,
    required this.isbn,
    required this.category,
    required this.description,
    required this.totalCopies,
    required this.availableCopies,
    required this.publishedYear,
    required this.publisher,
    required this.createdAt,
  });

  factory BookModel.fromMap(Map<String, dynamic> map, String id) {
    return BookModel(
      bookId: id,
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      isbn: map['isbn'] ?? '',
      category: map['category'] ?? '',
      description: map['description'] ?? '',
      totalCopies: map['totalCopies'] ?? 0,
      availableCopies: map['availableCopies'] ?? 0,
      publishedYear: map['publishedYear'] ?? 0,
      publisher: map['publisher'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'isbn': isbn,
      'category': category,
      'description': description,
      'totalCopies': totalCopies,
      'availableCopies': availableCopies,
      'publishedYear': publishedYear,
      'publisher': publisher,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}