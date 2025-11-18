import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/transaction.dart';

class FirestoreService {
  FirestoreService._();
  static final instance = FirestoreService._();

  CollectionReference<Map<String, dynamic>> _userTransactionsCol() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('transactions');
  }

  Stream<List<ExpenseTransaction>> watchTransactions() {
    return _userTransactionsCol()
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ExpenseTransaction.fromDoc(doc))
            .toList());
  }

  /// Watch latest [limit] transactions as a realtime stream.
  Stream<List<ExpenseTransaction>> watchTransactionsWithLimit(int limit) {
    return _userTransactionsCol()
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ExpenseTransaction.fromDoc(doc))
            .toList());
  }

  /// Stream of QuerySnapshot to allow callers to access the underlying
  /// DocumentSnapshots (useful for pagination cursors).
  Stream<QuerySnapshot<Map<String, dynamic>>>
      watchTransactionsSnapshotsWithLimit(int limit) {
    return _userTransactionsCol()
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots();
  }

  /// Fetch a page of transactions (non-realtime). If [startAfter] is provided,
  /// the page will start after that document. Returns the transactions and
  /// the last DocumentSnapshot for pagination.
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
      getTransactionsPage({
    QueryDocumentSnapshot<Map<String, dynamic>>? startAfter,
    int limit = 20,
  }) async {
    Query<Map<String, dynamic>> q =
        _userTransactionsCol().orderBy('date', descending: true).limit(limit);
    if (startAfter != null) q = q.startAfterDocument(startAfter);
    final snap = await q.get();
    return snap.docs;
  }

  Future<void> addTransaction(ExpenseTransaction tx) async {
    await _userTransactionsCol().add(tx.toMap());
  }

  Future<void> deleteTransaction(String id) async {
    await _userTransactionsCol().doc(id).delete();
  }
}
