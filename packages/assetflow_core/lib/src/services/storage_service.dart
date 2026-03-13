import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:assetflow_core/src/services/firebase_service.dart';

/// Shared storage operations for admin and mobile apps.
class StorageService {
  /// Upload image bytes (works on web and mobile). Returns download URL.
  static Future<String> uploadImageBytes({
    required Uint8List bytes,
    required String itemId,
    String? fileName,
  }) async {
    final user = FirebaseService.currentUser;
    if (user == null) throw Exception('User must be authenticated to upload images');
    final name = fileName ?? '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = FirebaseService.storage
        .ref()
        .child('items')
        .child(user.uid)
        .child(itemId)
        .child(name);
    await ref.putData(bytes);
    return ref.getDownloadURL();
  }
}
