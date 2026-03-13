import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:assetflow_core/src/services/firebase_service.dart' as fb;

class AdminService {
  static const String _adminsCollection = 'admins';
  static const String _usersCollection = 'users';
  static const String _authLogsCollection = 'authLogs';

  static Future<bool> isCurrentUserAdmin() async {
    try {
      final user = fb.FirebaseService.currentUser;
      if (user == null) return false;
      final adminDoc = await fb.FirebaseService.firestore
          .collection(_adminsCollection)
          .doc(user.uid)
          .get();
      if (adminDoc.exists && adminDoc.data()?['isAdmin'] == true) return true;
      final emailQuery = await fb.FirebaseService.firestore
          .collection(_adminsCollection)
          .where('email', isEqualTo: user.email)
          .where('isAdmin', isEqualTo: true)
          .limit(1)
          .get();
      if (emailQuery.docs.isNotEmpty) return true;
      final userDoc = await fb.FirebaseService.firestore
          .collection(_usersCollection)
          .doc(user.uid)
          .get();
      if (userDoc.exists) {
        final data = userDoc.data();
        return data?['role'] == 'admin' || data?['isAdmin'] == true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> hasAnyAdmins() async {
    try {
      final snapshot = await fb.FirebaseService.firestore
          .collection(_adminsCollection)
          .where('isAdmin', isEqualTo: true)
          .limit(1)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> isAdminEmail(String email) async {
    try {
      final query = await fb.FirebaseService.firestore
          .collection(_adminsCollection)
          .where('email', isEqualTo: email.toLowerCase())
          .where('isAdmin', isEqualTo: true)
          .limit(1)
          .get();
      return query.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  static Future<void> addAdmin({required String email, required String name}) async {
    final query = await fb.FirebaseService.firestore
        .collection(_usersCollection)
        .where('email', isEqualTo: email.toLowerCase())
        .limit(1)
        .get();
    String userId = query.docs.isNotEmpty
        ? query.docs.first.id
        : email.toLowerCase().replaceAll('@', '_').replaceAll('.', '_');
    await fb.FirebaseService.firestore
        .collection(_adminsCollection)
        .doc(userId)
        .set({
      'email': email.toLowerCase(),
      'name': name,
      'isAdmin': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> removeAdmin(String email) async {
    final query = await fb.FirebaseService.firestore
        .collection(_adminsCollection)
        .where('email', isEqualTo: email.toLowerCase())
        .limit(1)
        .get();
    if (query.docs.isNotEmpty) {
      await query.docs.first.reference.delete();
    }
  }

  static Stream<List<Map<String, dynamic>>> getAdminsStream() {
    return fb.FirebaseService.firestore
        .collection(_adminsCollection)
        .where('isAdmin', isEqualTo: true)
        .snapshots()
        .map((s) => s.docs.map((d) {
          final data = d.data();
          return {
            'id': d.id,
            'email': data['email'] ?? '',
            'name': data['name'] ?? '',
            'isAdmin': data['isAdmin'] ?? false,
          };
        }).toList());
  }

  static Stream<List<Map<String, dynamic>>> getUsersStream() {
    return fb.FirebaseService.firestore
        .collection(_usersCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) {
          final data = d.data();
          return {
            'id': d.id,
            'email': data['email'] ?? '',
            'displayName': data['displayName'] ?? '',
            'role': data['role'] ?? 'user',
            'isActive': data['isActive'] ?? true,
            'lastLoginAt': data['lastLoginAt'],
            'createdAt': data['createdAt'],
          };
        }).toList());
  }

  static Future<void> updateUserRole({
    required String userId,
    required String email,
    required String role,
    bool? isActive,
    Map<String, bool>? permissions,
  }) async {
    final batch = fb.FirebaseService.firestore.batch();
    final userRef = fb.FirebaseService.firestore.collection(_usersCollection).doc(userId);
    batch.update(userRef, {
      'role': role,
      if (isActive != null) 'isActive': isActive,
      if (permissions != null) 'permissions': permissions,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    final adminsRef = fb.FirebaseService.firestore.collection(_adminsCollection);
    if (role == 'admin' || role == 'super_admin') {
      batch.set(adminsRef.doc(userId), {
        'email': email.toLowerCase(),
        'name': email.toLowerCase(),
        'isAdmin': true,
        'role': role,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } else {
      final query = await adminsRef
          .where('email', isEqualTo: email.toLowerCase())
          .limit(1)
          .get();
      for (final doc in query.docs) batch.delete(doc.reference);
    }
    await batch.commit();
    final currentUid = fb.FirebaseService.currentUser?.uid ?? '';
    await logAuthEvent(
      event: 'role_updated',
      email: email.toLowerCase(),
      userId: userId,
      reason: 'role=$role by uid=$currentUid',
    );
  }

  static Future<void> logAuthEvent({
    required String event,
    required String email,
    String? userId,
    String? reason,
  }) async {
    try {
      await fb.FirebaseService.firestore.collection(_authLogsCollection).add({
        'event': event,
        'email': email.toLowerCase(),
        'userId': userId,
        'reason': reason,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  static Stream<List<Map<String, dynamic>>> getRecentAuthLogs({int limit = 50}) {
    return fb.FirebaseService.firestore
        .collection(_authLogsCollection)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((s) => s.docs.map((d) {
          final data = d.data();
          return {
            'id': d.id,
            'event': data['event'] ?? '',
            'email': data['email'] ?? '',
            'userId': data['userId'],
            'reason': data['reason'],
            'createdAt': data['createdAt'],
          };
        }).toList());
  }
}
