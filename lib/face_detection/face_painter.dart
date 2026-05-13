import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FacePainter extends CustomPainter {
  final List<Face> faces;
  final ui.Image image;
  final double scale;

  FacePainter(this.faces, this.image, [this.scale = 1.0]);

  @override
  void paint(Canvas canvas, Size size) {
    // Draw the image scaled to fit
    final srcRect = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    final dstRect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawImageRect(image, srcRect, dstRect, Paint());

    // Draw rectangles around detected faces
    for (final face in faces) {
      final rect = face.boundingBox;

      // Scale the coordinates
      final scaledRect = Rect.fromLTRB(
        rect.left * scale,
        rect.top * scale,
        rect.right * scale,
        rect.bottom * scale,
      );

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..color = Colors.green;

      canvas.drawRect(scaledRect, paint);

      // Draw face landmarks (eyes, nose, mouth)
      _drawLandmarks(canvas, face, scale);
    }
  }

  void _drawLandmarks(Canvas canvas, Face face, double scale) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    // Draw left eye
    final leftEye = face.landmarks[FaceLandmarkType.leftEye];
    if (leftEye != null) {
      canvas.drawCircle(
        Offset(leftEye.position.x * scale, leftEye.position.y * scale),
        5.0,
        paint..color = Colors.red,
      );
    }

    // Draw right eye
    final rightEye = face.landmarks[FaceLandmarkType.rightEye];
    if (rightEye != null) {
      canvas.drawCircle(
        Offset(rightEye.position.x * scale, rightEye.position.y * scale),
        5.0,
        paint..color = Colors.red,
      );
    }

    // Draw nose
    final nose = face.landmarks[FaceLandmarkType.noseBase];
    if (nose != null) {
      canvas.drawCircle(
        Offset(nose.position.x * scale, nose.position.y * scale),
        5.0,
        paint..color = Colors.blue,
      );
    }

    // Draw mouth
    final mouth = face.landmarks[FaceLandmarkType.bottomMouth];
    if (mouth != null) {
      canvas.drawCircle(
        Offset(mouth.position.x * scale, mouth.position.y * scale),
        5.0,
        paint..color = Colors.yellow,
      );
    }
  }

  @override
  bool shouldRepaint(FacePainter oldDelegate) {
    return oldDelegate.faces != faces || oldDelegate.image != image || oldDelegate.scale != scale;
  }
}