import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:goalgenius/models/tip.dart';

class TipService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Convert Tip to Firestore Map
  Map<String, dynamic> _tipToMap(Tip tip) {
    return {
      'home': tip.home,
      'away': tip.away,
      'date': tip.date,
      'time': tip.time,
      'odd': tip.odd,
      'pick': tip.pick,
      'type': tip.type,
      'results': tip.results,
      'status': tip.status,
      'won': tip.won,
      'premium': tip.premium,
    };
  }

  // Add Tip
  /*Future<Tip?> addTip(Tip tip) async {
    try {
      await _firestore.collection("tips").doc(tip.id).set(_tipToMap(tip));
      final doc = await _firestore.collection("tips").doc(tip.id).get();
    } catch (e) {
      print("Error adding tip: $e");
    }
    return null;
  }*/

  Future<Tip?> addTip(Tip tip) async {
    try {
      final docRef = _firestore.collection("tips").doc(tip.id);
      await docRef.set(_tipToMap(tip));
      final docSnapshot = await docRef.get();
      if (docSnapshot.exists) {
        return Tip.fromFirestore(docSnapshot);
      }
    } catch (e) {
      print("Error adding tip: $e");
    }
    return null;
  }

  Future<Tip?> updateTip(Tip tip) async {
    try {
      final docRef = _firestore.collection("tips").doc(tip.id);
      await docRef.update(_tipToMap(tip));
      final docSnapshot = await docRef.get();
      if (docSnapshot.exists) {
        return Tip.fromFirestore(docSnapshot);
      }
    } catch (e) {
      print("Error adding tip: $e");
    }
    return null;
  }
}
