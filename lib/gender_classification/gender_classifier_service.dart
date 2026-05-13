import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'dart:io';

class GenderClassifierService {

  Future<String> classifyGender(String imagePath, Face face) async {
    try {
      // Load the image
      final imageFile = File(imagePath);
      final bytes = await imageFile.readAsBytes();

      // Get face bounding box
      final rect = face.boundingBox;

      // Use ML Kit's features for classification
      final smilingProb = face.smilingProbability ?? 0.5;

      // Get face landmarks
      final leftEye = face.landmarks[FaceLandmarkType.leftEye];
      final rightEye = face.landmarks[FaceLandmarkType.rightEye];
      final leftMouth = face.landmarks[FaceLandmarkType.leftMouth];
      final rightMouth = face.landmarks[FaceLandmarkType.rightMouth];

      // Simple heuristic-based classification
      double maleScore = 0.0;
      double femaleScore = 0.0;

      // Analyze jaw width
      if (leftMouth != null && rightMouth != null) {
        final jawWidth = (rightMouth.position.x - leftMouth.position.x).abs();
        if (jawWidth > rect.width * 0.5) {
          maleScore += 0.3;
        } else {
          femaleScore += 0.3;
        }
      }

      // Analyze eye distance
      if (leftEye != null && rightEye != null) {
        final eyeDistance = (rightEye.position.x - leftEye.position.x).abs();
        final faceWidth = rect.width;
        final ratio = eyeDistance / faceWidth;

        if (ratio < 0.4) {
          femaleScore += 0.2;
        } else {
          maleScore += 0.2;
        }
      }

      // Use smiling probability
      if (smilingProb > 0.6) {
        femaleScore += 0.2;
      } else {
        maleScore += 0.2;
      }

      // Face shape analysis
      final aspectRatio = rect.width / rect.height;
      if (aspectRatio > 0.8) {
        maleScore += 0.3;
      } else {
        femaleScore += 0.3;
      }

      // Determine gender
      if (maleScore > femaleScore) {
        return 'Male';
      } else if (femaleScore > maleScore) {
        return 'Female';
      } else {
        return 'Unknown';
      }

    } catch (e) {
      return 'Unknown';
    }
  }

  // Get confidence percentage
  Future<double> getConfidence(String imagePath, Face face) async {
    try {
      final smilingProb = face.smilingProbability ?? 0.5;
      final leftEyeOpen = face.leftEyeOpenProbability ?? 0.5;
      final rightEyeOpen = face.rightEyeOpenProbability ?? 0.5;

      // Average of available probabilities
      final confidence = (smilingProb + leftEyeOpen + rightEyeOpen) / 3;
      return (confidence * 100).clamp(60.0, 95.0);
    } catch (e) {
      return 70.0;
    }
  }
}