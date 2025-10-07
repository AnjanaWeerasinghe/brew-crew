import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Users collection
  CollectionReference get users => _db.collection('users');

  // Products collection
  CollectionReference get products => _db.collection('products');

  // Orders collection
  CollectionReference get orders => _db.collection('orders');

  Future<void> createProduct(Map<String, dynamic> data) async {
    await products.add(data);
  }

  Stream<QuerySnapshot> productsStream() => products.snapshots();

  Future<void> createOrder(Map<String, dynamic> data) async {
    await orders.add(data);
  }
}
