import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:assetflow_core/src/services/firebase_service.dart';
import 'package:assetflow_core/src/models/item_model.dart';

class ItemService {
  static const String _collection = 'items';

  static Stream<List<ItemModel>> getItemsStream() {
    final user = FirebaseService.currentUser;
    if (user == null) return Stream.value([]);
    return FirebaseService.firestore
        .collection(_collection)
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => ItemModel.fromMap(d.data(), d.id)).toList());
  }

  static Future<ItemModel?> getItemById(String id) async {
    try {
      final doc = await FirebaseService.firestore.collection(_collection).doc(id).get();
      if (doc.exists) return ItemModel.fromMap(doc.data()!, doc.id);
      return null;
    } catch (e) {
      throw Exception('Failed to get item: $e');
    }
  }

  static Future<String> createItem(ItemModel item) async {
    final user = FirebaseService.currentUser;
    if (user == null) throw Exception('User must be authenticated to create items');
    try {
      final docRef = await FirebaseService.firestore.collection(_collection).add({
        ...item.toMap(),
        'userId': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create item: $e');
    }
  }

  static Future<void> updateItem(ItemModel item) async {
    final user = FirebaseService.currentUser;
    if (user == null) throw Exception('User must be authenticated to update items');
    try {
      await FirebaseService.firestore.collection(_collection).doc(item.id).update({
        ...item.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update item: $e');
    }
  }

  static Future<void> deleteItem(String id) async {
    final user = FirebaseService.currentUser;
    if (user == null) throw Exception('User must be authenticated to delete items');
    try {
      await FirebaseService.firestore.collection(_collection).doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete item: $e');
    }
  }

  static Future<ItemModel?> getItemByQrCode(String qrCodeId) async {
    final user = FirebaseService.currentUser;
    if (user == null) return null;
    try {
      final q = await FirebaseService.firestore
          .collection(_collection)
          .where('userId', isEqualTo: user.uid)
          .where('qrCodeId', isEqualTo: qrCodeId)
          .limit(1)
          .get();
      if (q.docs.isNotEmpty) {
        final d = q.docs.first;
        return ItemModel.fromMap(d.data(), d.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get item by QR code: $e');
    }
  }

  static Stream<List<ItemModel>> getAllItemsStream() {
    return FirebaseService.firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => ItemModel.fromMap(d.data(), d.id)).toList());
  }
}
