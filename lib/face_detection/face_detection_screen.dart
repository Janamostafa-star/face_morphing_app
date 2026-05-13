import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'face_detection_service.dart';
import 'face_painter.dart';
import '../gender_classification/gender_classifier_service.dart';

class FaceDetectionScreen extends StatefulWidget {
  final String imagePath;

  const FaceDetectionScreen({super.key, required this.imagePath});

  @override
  State<FaceDetectionScreen> createState() => _FaceDetectionScreenState();
}

class _FaceDetectionScreenState extends State<FaceDetectionScreen> {
  final FaceDetectionService _faceDetectionService = FaceDetectionService();
  final GenderClassifierService _genderClassifier = GenderClassifierService();

  List<Face> _faces = [];
  final Map<int, String> _genderResults = {}; // Store gender for each face
  final Map<int, double> _confidences = {}; // Store confidence for each face
  ui.Image? _image;
  bool _isLoading = true;
  String _message = 'Detecting faces...';

  @override
  void initState() {
    super.initState();
    _detectFaces();
  }

  Future<void> _detectFaces() async {
    try {
      // Load the image
      final imageFile = File(widget.imagePath);
      final bytes = await imageFile.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();

      setState(() {
        _image = frame.image;
      });

      // Detect faces
      final faces = await _faceDetectionService.detectFaces(widget.imagePath);

      if (faces.isNotEmpty) {
        setState(() {
          _message = 'Classifying gender...';
        });

        // Classify gender for each face
        for (int i = 0; i < faces.length; i++) {
          final gender = await _genderClassifier.classifyGender(
            widget.imagePath,
            faces[i],
          );
          final confidence = await _genderClassifier.getConfidence(
            widget.imagePath,
            faces[i],
          );

          _genderResults[i] = gender;
          _confidences[i] = confidence;
        }
      }

      setState(() {
        _faces = faces;
        _isLoading = false;
        if (faces.isEmpty) {
          _message = 'No faces detected';
        } else {
          _message = '${faces.length} face(s) detected';
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _message = 'Error: ${e.toString()}';
      });
    }
  }

  @override
  void dispose() {
    _faceDetectionService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Face Detection & Gender'),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(_message),
          ],
        ),
      )
          : Column(
        children: [
          // Result message
          Container(
            padding: const EdgeInsets.all(16),
            color: _faces.isEmpty ? Colors.orange : Colors.green,
            width: double.infinity,
            child: Text(
              _message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // Gender Results
          if (_faces.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.blue[50],
              child: Column(
                children: [
                  const Text(
                    'Gender Classification Results:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(_faces.length, (index) {
                    final gender = _genderResults[index] ?? 'Unknown';
                    final confidence = _confidences[index] ?? 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            gender == 'Male'
                                ? Icons.male
                                : gender == 'Female'
                                ? Icons.female
                                : Icons.help_outline,
                            color: gender == 'Male'
                                ? Colors.blue
                                : gender == 'Female'
                                ? Colors.pink
                                : Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Face ${index + 1}: $gender (${confidence.toStringAsFixed(1)}%)',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

          // Image with face detection overlay
          Expanded(
            child: _image == null
                ? const Center(child: Text('Failed to load image'))
                : InteractiveViewer(
              panEnabled: true,
              boundaryMargin: const EdgeInsets.all(20),
              minScale: 0.5,
              maxScale: 4,
              child: Center(
                child: CustomPaint(
                  painter: FacePainter(_faces, _image!),
                  child: SizedBox(
                    width: _image!.width.toDouble(),
                    height: _image!.height.toDouble(),
                  ),
                ),
              ),
            ),
          ),

          // Legend
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[200],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLegendItem(Colors.green, 'Face Box'),
                _buildLegendItem(Colors.red, 'Eyes'),
                _buildLegendItem(Colors.blue, 'Nose'),
                _buildLegendItem(Colors.yellow, 'Mouth'),
              ],
            ),
          ),

          // Buttons
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Take Another'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _faces.isEmpty ? null : () {
                      // TODO: Navigate to morphing screen
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Morphing feature coming soon!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.auto_fix_high),
                    label: const Text('Apply Morphing'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}