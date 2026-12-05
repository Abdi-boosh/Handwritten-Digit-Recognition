import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:handwritten_digit_recognition/controller/history_controller.dart';
import 'package:intl/intl.dart';
import 'upload_digit_screen.dart'; // Make sure this import is included

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final HistoryController historyController = Get.find<HistoryController>();

  @override
  void initState() {
    super.initState();
    historyController.loadPredictions(); // Load Firestore data
  }

  // Confirm delete for a single entry
  void _confirmDeleteSingle(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Delete Entry"),
        content: Text("Are you sure you want to delete this history entry?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Cancel
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              historyController.deletePrediction(index);
              Navigator.pop(context); // Close dialog
            },
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Confirm delete for all history
  void _confirmDeleteAll() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Clear All History"),
        content: Text("Are you sure you want to delete all history records?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Cancel
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              historyController.clearHistory();
              Navigator.pop(context); // Close dialog
            },
            child: Text("Delete All", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(

        title: Text("Prediction History", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Color(0xFF002D62),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_forever),
            onPressed: _confirmDeleteAll, // Clear all history
          ),
        ],
      ),
      body: Obx(() {
        if (historyController.predictions.isEmpty) {
          return Center(
            child: Text("No prediction history yet.",
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          );
        }

        return ListView.builder(
          itemCount: historyController.predictions.length,
          itemBuilder: (context, index) {
            final entry = historyController.predictions[index];
            final formattedTime = DateFormat('yyyy-MM-dd HH:mm').format(entry.timestamp);
            final isCorrect = entry.actualLabel == entry.predictedLabel;
            final statusColor = isCorrect ? Colors.green : Colors.red;

            return Card(
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                title: Text(
                  "Actual: ${entry.actualLabel} → Predicted: ${entry.predictedLabel}",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: statusColor),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 4),
                    Text("Accuracy: ${(entry.accuracy * 100).toStringAsFixed(2)}%"),
                    Text("Time: $formattedTime"),
                  ],
                ),
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmDeleteSingle(index), // Delete confirmation
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
