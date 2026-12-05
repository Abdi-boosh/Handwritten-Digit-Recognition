import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class PredictionEntry {
  final String actualLabel;
  final String predictedLabel;
  final double accuracy;
  final DateTime timestamp;
  final String id; // Firestore doc ID

  PredictionEntry({
    required this.actualLabel,
    required this.predictedLabel,
    required this.accuracy,
    required this.timestamp,
    required this.id,
  });
}

class HistoryController extends GetxController {
  var predictions = <PredictionEntry>[].obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> loadPredictions() async {
    final snapshot = await _firestore
        .collection('history')
        .orderBy('timestamp', descending: true)
        .get();

    predictions.value = snapshot.docs.map((doc) {
      final data = doc.data();
      return PredictionEntry(
        id: doc.id,
        actualLabel: data['actualLabel'],
        predictedLabel: data['predictedLabel'],
        accuracy: (data['accuracy'] ?? 0.0).toDouble(),
        timestamp: (data['timestamp'] as Timestamp).toDate(),
      );
    }).toList();
  }

  Future<void> addPrediction({
    required String actualLabel,
    required String predictedLabel,
    required double accuracy,
  }) async {
    final docRef = await _firestore.collection('history').add({
      'actualLabel': actualLabel,
      'predictedLabel': predictedLabel,
      'accuracy': accuracy,
      'timestamp': DateTime.now(),
    });

    predictions.insert(
      0,
      PredictionEntry(
        id: docRef.id,
        actualLabel: actualLabel,
        predictedLabel: predictedLabel,
        accuracy: accuracy,
        timestamp: DateTime.now(),
      ),
    );
  }

  Future<void> deletePrediction(int index) async {
    final entry = predictions[index];
    await _firestore.collection('history').doc(entry.id).delete();
    predictions.removeAt(index);
  }

  Future<void> clearHistory() async {
    final batch = _firestore.batch();
    for (var entry in predictions) {
      batch.delete(_firestore.collection('history').doc(entry.id));
    }
    await batch.commit();
    predictions.clear();
  }
}
