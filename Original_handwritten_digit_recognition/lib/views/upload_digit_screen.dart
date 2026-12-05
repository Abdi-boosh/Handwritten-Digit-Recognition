import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:handwritten_digit_recognition/controller/history_controller.dart';
import 'package:handwritten_digit_recognition/controller/theme_controller.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'history_screen.dart';

class UploadDigitScreen extends StatefulWidget {
  const UploadDigitScreen({super.key});

  @override
  _UploadDigitScreenState createState() => _UploadDigitScreenState();
}

class _UploadDigitScreenState extends State<UploadDigitScreen> {
  final themeController = Get.find<ThemeController>();
  final historyController = Get.find<HistoryController>();

  File? _image;
  String? _prediction;
  double? _accuracy;
  bool _isLoading = false;
  final TextEditingController actualLabelController = TextEditingController();

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        _image = File(picked.path);
        _prediction = null;
        _accuracy = null;
        actualLabelController.clear();
      });
    }
  }

  Future<void> _predictDigit() async {
    if (_image == null || actualLabelController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Select an image and enter actual label.")),
      );
      return;
    }

    final uri = Uri.parse('http://192.168.199.176:5000/predict');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('file', _image!.path));

    try {
      setState(() => _isLoading = true);

      final response = await request.send();
      final result = await response.stream.bytesToString();
      final decoded = jsonDecode(result);

      final prediction = decoded['prediction'].toString();
      final accuracy = double.tryParse(decoded['accuracy'].toString()) ?? 0.0;

      print("🎯 Prediction: $prediction — Accuracy: $accuracy");

      setState(() {
        _prediction = prediction;
        _accuracy = accuracy;
        _isLoading = false;
      });

      historyController.addPrediction(
        actualLabel: actualLabelController.text.trim(),
        predictedLabel: prediction,
        accuracy: accuracy,
      );
    } catch (e) {
      setState(() {
        _prediction = "Error: $e";
        _accuracy = null;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor ?? Colors.white,
        elevation: 1,
        centerTitle: true,
        title: Text(
          "HDR",
          style: TextStyle(
            color: Colors.blueGrey[800],
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.dark_mode, color: Colors.black87),
            onPressed: () => themeController.toggleTheme(),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _image != null
                  ? Image.file(_image!, height: 200)
                  : Text("No image selected.", style: TextStyle(color: Colors.grey[700])),

              SizedBox(height: 20),

              TextField(
                controller: actualLabelController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Actual Label (e.g. 7)",
                  border: OutlineInputBorder(),
                ),
              ),

              SizedBox(height: 20),

              if (_isLoading)
                CircularProgressIndicator()
              else if (_prediction != null && _prediction!.isNotEmpty)
                Column(
                  children: [
                    Text(
                      "Prediction: $_prediction",
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF002D62)),
                    ),
                    if (_accuracy != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          "Accuracy: ${(_accuracy! * 100).toStringAsFixed(2)}%",
                          style: TextStyle(fontSize: 18, color: Colors.green[700], fontWeight: FontWeight.w500),
                        ),
                      ),
                  ],
                ),

              SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _pickImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF002D62),
                        minimumSize: Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text("Pick Image",style: TextStyle(color: Colors.white),),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _predictDigit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF002D62),
                        minimumSize: Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text("Predict",style: TextStyle(color: Colors.white),),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
