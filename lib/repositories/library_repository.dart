import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/book_model.dart';
import '../models/borrow_model.dart';

class LibraryRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- 3.1. USER REPOSITORY ---
  Future<void> addUser(UserModel user) async {
    await _firestore.collection('users').doc(user.userId).set({
      ...user.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<UserModel?> getUserById(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  Future<List<UserModel>> getAllUsers() async {
    final snapshot = await _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => UserModel.fromMap(doc.data(), doc.id)).toList();
  }

  Future<void> updateUser(String userId, Map<String, dynamic> updates) async {
    await _firestore.collection('users').doc(userId).update(updates);
  }

  Future<void> deleteUser(String userId) async {
    final activeBorrows = await _firestore
        .collection('borrows')
        .where('userId', isEqualTo: userId)
        .where('status', isNotEqualTo: 'returned')
        .get();

    if (activeBorrows.docs.isNotEmpty) {
      throw Exception("Cannot delete user with active borrows");
    }
    await _firestore.collection('users').doc(userId).delete();
  }

  // --- 3.2. BOOK REPOSITORY ---
  Future<void> addBook(BookModel book) async {
    await _firestore.collection('books').add({
      ...book.toMap(),
      'availableCopies': book.totalCopies,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<BookModel?> getBookById(String bookId) async {
    final doc = await _firestore.collection('books').doc(bookId).get();
    if (doc.exists) {
      return BookModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  Future<List<BookModel>> getAllBooks() async {
    final snapshot = await _firestore.collection('books').orderBy('title').get();
    return snapshot.docs.map((doc) => BookModel.fromMap(doc.data(), doc.id)).toList();
  }

  Future<List<BookModel>> searchBooks(String keyword) async {
    final snapshot = await _firestore.collection('books').get();
    final searchKey = keyword.toLowerCase();
    return snapshot.docs
        .map((doc) => BookModel.fromMap(doc.data(), doc.id))
        .where((book) =>
            book.title.toLowerCase().contains(searchKey) ||
            book.author.toLowerCase().contains(searchKey) ||
            book.isbn.contains(searchKey))
        .toList();
  }

  Future<List<BookModel>> getBooksByCategory(String category) async {
    final snapshot = await _firestore
        .collection('books')
        .where('category', isEqualTo: category)
        .get();
    return snapshot.docs.map((doc) => BookModel.fromMap(doc.data(), doc.id)).toList();
  }

  Future<void> updateBook(String bookId, Map<String, dynamic> updates) async {
    await _firestore.collection('books').doc(bookId).update(updates);
  }

  // --- 3.3. BORROW REPOSITORY ---
  Future<void> borrowBook(String userId, String bookId, int daysToBorrow) async {
    return _firestore.runTransaction((transaction) async {
      DocumentReference bookRef = _firestore.collection('books').doc(bookId);
      DocumentSnapshot bookSnapshot = await transaction.get(bookRef);

      int available = bookSnapshot.get('availableCopies');
      if (available <= 0) throw Exception("Sách đã hết bản copy");

      QuerySnapshot activeBorrows = await _firestore
          .collection('borrows')
          .where('userId', isEqualTo: userId)
          .where('status', isNotEqualTo: 'returned')
          .get();

      if (activeBorrows.docs.length >= 5) throw Exception("User đã mượn tối đa 5 cuốn");

      DocumentReference borrowRef = _firestore.collection('borrows').doc();
      DateTime now = DateTime.now();
      
      transaction.set(borrowRef, {
        'userId': userId,
        'bookId': bookId,
        'borrowDate': Timestamp.fromDate(now),
        'dueDate': Timestamp.fromDate(now.add(Duration(days: daysToBorrow))),
        'status': 'borrowed',
        'returnDate': null,
        'notes': null,
      });

      transaction.update(bookRef, {'availableCopies': available - 1});
    });
  }

  Future<void> returnBook(String borrowId) async {
    return _firestore.runTransaction((transaction) async {
      DocumentReference borrowRef = _firestore.collection('borrows').doc(borrowId);
      DocumentSnapshot borrowSnapshot = await transaction.get(borrowRef);

      String bookId = borrowSnapshot.get('bookId');
      DocumentReference bookRef = _firestore.collection('books').doc(bookId);
      DocumentSnapshot bookSnapshot = await transaction.get(bookRef);

      transaction.update(borrowRef, {
        'returnDate': Timestamp.now(),
        'status': 'returned',
      });

      int available = bookSnapshot.get('availableCopies');
      transaction.update(bookRef, {'availableCopies': available + 1});
    });
  }

  Future<List<BorrowModel>> getBorrowsByUser(String userId) async {
    final snapshot = await _firestore
        .collection('borrows')
        .where('userId', isEqualTo: userId)
        .orderBy('borrowDate', descending: true)
        .get();
    return snapshot.docs.map((doc) => BorrowModel.fromMap(doc.data(), doc.id)).toList();
  }

  Future<List<BorrowModel>> getBorrowsByBook(String bookId) async {
    final snapshot = await _firestore
        .collection('borrows')
        .where('bookId', isEqualTo: bookId)
        .orderBy('borrowDate', descending: true)
        .get();
    return snapshot.docs.map((doc) => BorrowModel.fromMap(doc.data(), doc.id)).toList();
  }

  Future<List<BorrowModel>> getActiveBorrows() async {
    final snapshot = await _firestore
        .collection('borrows')
        .where('status', isNotEqualTo: 'returned')
        .get();
    return snapshot.docs.map((doc) => BorrowModel.fromMap(doc.data(), doc.id)).toList();
  }
}