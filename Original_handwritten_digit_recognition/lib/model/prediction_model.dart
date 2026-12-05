import 'dart:io';

class PredictionHistoryItem {
  final File image;
  final String prediction;

  PredictionHistoryItem({required this.image, required this.prediction});
}
