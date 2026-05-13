import 'dart:ui' as ui;
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:flutter/foundation.dart'; // Required for WriteBuffer

class FaceDetectionService {
  late FaceDetector _faceDetector;

  FaceDetectionService() {
    final options = FaceDetectorOptions(
      enableContours: true,
      enableLandmarks: true,
      performanceMode: FaceDetectorMode.fast, // Changed to FAST for better FPS
    );
    _faceDetector = FaceDetector(options: options);
  }

  Future<List<Face>> detectFaces(CameraImage image) async {
    final inputImage = _convertCameraImage(image);
    if (inputImage == null) return [];
    try {
      return await _faceDetector.processImage(inputImage);
    } catch (e) {
      return [];
    }
  }

  InputImage? _convertCameraImage(CameraImage image) {
    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    final ui.Size imageSize = ui.Size(
      image.width.toDouble(),
      image.height.toDouble(),
    );

    // Front camera is usually rotated 270 on Android
    final inputImageData = InputImageMetadata(
      size: imageSize,
      rotation: InputImageRotation.rotation270deg,
      format: InputImageFormat.nv21,
      bytesPerRow: image.planes[0].bytesPerRow,
    );

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: inputImageData,
    );
  }

  void dispose() {
    _faceDetector.close();
  }
}