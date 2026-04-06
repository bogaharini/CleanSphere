import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PointsService {
  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<void> addPoints(int points) async {
    final uid = _auth.currentUser!.uid;

    await _firestore.collection('users').doc(uid).set({
      'points': FieldValue.increment(points),
    }, SetOptions(merge: true));
  }

  static Stream<int> getUserPoints() {
    final uid = _auth.currentUser!.uid;

    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => (doc.data()?['points'] ?? 0) as int);
  }
}