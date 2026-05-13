import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class MorphingService {
  // Apply morphing effect to the image
  Future<ui.Image?> applyMorph({
    required ui.Image originalImage,
    required ui.Image morphImage,
    required Face face,
    required double intensity,
    required bool isAnimal,
  }) async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final paint = Paint();

      // Draw original image
      canvas.drawImage(originalImage, Offset.zero, paint);

      if (intensity > 0.0) {
        // Get face bounds
        final faceRect = face.boundingBox;

        // Calculate morph overlay position and size
        final morphRect = _calculateMorphRect(faceRect, originalImage, isAnimal);

        // Create paint with opacity based on intensity
        final morphPaint = Paint()
          ..color = Colors.white.withValues(alpha: intensity);

        // Draw morph image with blend mode
        canvas.save();
        canvas.drawImageRect(
          morphImage,
          Rect.fromLTWH(
            0,
            0,
            morphImage.width.toDouble(),
            morphImage.height.toDouble(),
          ),
          morphRect,
          morphPaint,
        );
        canvas.restore();
      }

      final picture = recorder.endRecording();
      final resultImage = await picture.toImage(
        originalImage.width,
        originalImage.height,
      );

      return resultImage;
    } catch (e) {
      debugPrint('Error applying morph: $e');
      return null;
    }
  }

  // Calculate the rectangle for morph overlay
  Rect _calculateMorphRect(
      Rect faceRect,
      ui.Image originalImage,
      bool isAnimal,
      ) {
    if (isAnimal) {
      // For animals, cover more area including ears
      final expandX = faceRect.width * 0.3;
      final expandY = faceRect.height * 0.4;

      return Rect.fromLTRB(
        (faceRect.left - expandX).clamp(0.0, originalImage.width.toDouble()),
        (faceRect.top - expandY).clamp(0.0, originalImage.height.toDouble()),
        (faceRect.right + expandX).clamp(0.0, originalImage.width.toDouble()),
        (faceRect.bottom + expandY * 0.5).clamp(0.0, originalImage.height.toDouble()),
      );
    } else {
      // For human faces, use face bounds with slight expansion
      final expandX = faceRect.width * 0.15;
      final expandY = faceRect.height * 0.2;

      return Rect.fromLTRB(
        (faceRect.left - expandX).clamp(0.0, originalImage.width.toDouble()),
        (faceRect.top - expandY).clamp(0.0, originalImage.height.toDouble()),
        (faceRect.right + expandX).clamp(0.0, originalImage.width.toDouble()),
        (faceRect.bottom + expandY * 0.5).clamp(0.0, originalImage.height.toDouble()),
      );
    }
  }

  // Apply addon overlay (glasses, mustache, etc.)
  Future<ui.Image?> applyAddon({
    required ui.Image originalImage,
    required ui.Image addonImage,
    required Face face,
    required String addonType,
  }) async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      // Draw original image
      canvas.drawImage(originalImage, Offset.zero, Paint());

      // Get face landmarks
      final faceRect = face.boundingBox;

      // Position addon based on type
      Rect addonRect;
      switch (addonType.toLowerCase()) {
        case 'glasses':
          addonRect = _calculateGlassesPosition(face, faceRect);
          break;
        case 'moustache':
          addonRect = _calculateMoustachePosition(face, faceRect);
          break;
        case 'wig':
          addonRect = _calculateWigPosition(faceRect);
          break;
        case 'makeup':
          addonRect = faceRect;
          break;
        default:
          addonRect = faceRect;
      }

      // Draw addon
      canvas.drawImageRect(
        addonImage,
        Rect.fromLTWH(
          0,
          0,
          addonImage.width.toDouble(),
          addonImage.height.toDouble(),
        ),
        addonRect,
        Paint(),
      );

      final picture = recorder.endRecording();
      final resultImage = await picture.toImage(
        originalImage.width,
        originalImage.height,
      );

      return resultImage;
    } catch (e) {
      debugPrint('Error applying addon: $e');
      return null;
    }
  }

  Rect _calculateGlassesPosition(Face face, Rect faceRect) {
    final leftEye = face.landmarks[FaceLandmarkType.leftEye]?.position;
    final rightEye = face.landmarks[FaceLandmarkType.rightEye]?.position;

    if (leftEye != null && rightEye != null) {
      final eyeDistance = (rightEye.x - leftEye.x).abs();
      final glassesWidth = eyeDistance * 2.5;
      final glassesHeight = glassesWidth * 0.4;

      // FIXED: Added .toDouble()
      final centerX = (leftEye.x + rightEye.x) / 2.0;
      final centerY = (leftEye.y + rightEye.y) / 2.0;

      return Rect.fromCenter(
        center: Offset(centerX.toDouble(), centerY.toDouble()),
        width: glassesWidth.toDouble(),
        height: glassesHeight.toDouble(),
      );
    }

    // Fallback
    return Rect.fromLTWH(
      faceRect.left,
      faceRect.top + faceRect.height * 0.3,
      faceRect.width,
      faceRect.height * 0.3,
    );
  }

  Rect _calculateMoustachePosition(Face face, Rect faceRect) {
    final nose = face.landmarks[FaceLandmarkType.noseBase]?.position;
    final mouth = face.landmarks[FaceLandmarkType.bottomMouth]?.position;

    if (nose != null && mouth != null) {
      final moustacheWidth = faceRect.width * 0.5;
      final moustacheHeight = (mouth.y - nose.y).abs() * 0.8;

      // FIXED: Added .toDouble() explicitly
      final centerX = nose.x.toDouble();
      final centerY = nose.y.toDouble() + (mouth.y - nose.y).toDouble() * 0.3;

      return Rect.fromCenter(
        center: Offset(centerX, centerY),
        width: moustacheWidth,
        height: moustacheHeight,
      );
    }

    // Fallback
    return Rect.fromLTWH(
      faceRect.left + faceRect.width * 0.25,
      faceRect.top + faceRect.height * 0.6,
      faceRect.width * 0.5,
      faceRect.height * 0.2,
    );
  }

  Rect _calculateWigPosition(Rect faceRect) {
    return Rect.fromLTWH(
      faceRect.left - faceRect.width * 0.2,
      faceRect.top - faceRect.height * 0.5,
      faceRect.width * 1.4,
      faceRect.height * 0.8,
    );
  }
}